// Legt Feedback und Bug-Meldungen aus der App als Issue in GitHub an.
//
// Der GitHub-Token liegt als Secret GITHUB_TOKEN in Supabase, damit ihn niemand
// aus der App auslesen kann. Er braucht für das Repository nur das Recht
// „Issues: Read and write“. Gespeichert wird in Supabase nichts.
import "jsr:@supabase/functions-js/edge-runtime.d.ts";

const REPOSITORY_URL = "https://api.github.com/repos/Marcel9494/RaceUp";

const ISSUE_TYPES: Record<string, { milestone: string; label: string }> = {
  feedback: { milestone: "User: Feedback", label: "user feedback" },
  bug_report: { milestone: "User: Bug Report", label: "user bug report" },
};

// Müssen zu den Grenzen in der App passen (input_validators.dart).
const MAX_TITLE_LENGTH = 100;
const MAX_MESSAGE_LENGTH = 2000;

function respond(status: number, error?: string): Response {
  return new Response(JSON.stringify(error ? { error } : { success: true }), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}

/** Gibt die ID des angemeldeten Benutzers oder Gastes zurück. */
async function loadUserId(headers: Headers) {
  const authorization = headers.get("Authorization");
  if (!authorization) {
    return null;
  }
  const response = await fetch(`${Deno.env.get("SUPABASE_URL")}/auth/v1/user`, {
    headers: {
      Authorization: authorization,
      apikey: headers.get("apikey") ?? Deno.env.get("SUPABASE_ANON_KEY")!,
    },
  });
  return response.ok ? (await response.json()).id as string : null;
}

function requestGitHub(path: string, token: string, body?: unknown) {
  return fetch(`${REPOSITORY_URL}${path}`, {
    method: body ? "POST" : "GET",
    headers: {
      Authorization: `Bearer ${token}`,
      Accept: "application/vnd.github+json",
      "Content-Type": "application/json",
      "User-Agent": "RaceUp",
    },
    body: body ? JSON.stringify(body) : undefined,
  });
}

function readText(value: unknown, maxLength: number): string | null {
  const text = typeof value === "string" ? value.trim() : "";
  return text.length > 0 && text.length <= maxLength ? text : null;
}

/** Verhindert, dass ein @name in der Nachricht andere benachrichtigt. */
function disableMentions(text: string): string {
  return text.replaceAll("@", "@\u200b");
}

Deno.serve(async (request: Request) => {
  if (request.method !== "POST") {
    return respond(405, "method_not_allowed");
  }
  const userId = await loadUserId(request.headers);
  if (!userId) {
    return respond(401, "not_signed_in");
  }

  const input = await request.json().catch(() => null);
  const type = Object.hasOwn(ISSUE_TYPES, input?.type)
    ? ISSUE_TYPES[input.type]
    : null;
  const title = readText(input?.title, MAX_TITLE_LENGTH);
  const message = readText(input?.message, MAX_MESSAGE_LENGTH);
  const appVersion = readText(input?.app_version, 50);
  if (!type || !title || !message || !appVersion) {
    return respond(400, "invalid_input");
  }

  const token = Deno.env.get("GITHUB_TOKEN");
  if (!token) {
    console.error("Das Secret GITHUB_TOKEN fehlt.");
    return respond(500, "not_configured");
  }

  const milestones = await requestGitHub("/milestones?per_page=100", token);
  if (!milestones.ok) {
    console.error("Meilensteine nicht geladen:", milestones.status);
    return respond(502, "github_error");
  }
  const milestone = (await milestones.json()).find(
    (entry: { title: string }) => entry.title === type.milestone,
  );
  if (!milestone) {
    console.error("Meilenstein nicht gefunden:", type.milestone);
    return respond(502, "milestone_not_found");
  }

  // Das Repository ist öffentlich, daher steht hier keine E-Mail-Adresse. Sie
  // lässt sich in Supabase über die Benutzer-ID nachsehen.
  const issue = await requestGitHub("/issues", token, {
    title: disableMentions(title),
    body: `${disableMentions(message)}\n\n-----\n` +
      `App-Version: ${disableMentions(appVersion)}\nBenutzer-ID: ${userId}`,
    milestone: milestone.number,
    labels: [type.label],
  });
  if (issue.status !== 201) {
    console.error("Issue nicht angelegt:", issue.status);
    return respond(502, "github_error");
  }
  return respond(201);
});
