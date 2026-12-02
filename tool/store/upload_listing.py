"""Uploads the Play Store listing (text, icon, feature graphic, screenshots).

    python tool/store/upload_listing.py <service-account.json> \
        --email you@example.com [--website https://...] [--dry-run]

Reads store/android/. Replaces the en-US listing text and all images of
each type. Commits a single edit, so either everything changes or nothing does.
"""
import argparse
import sys
from pathlib import Path

from google.oauth2 import service_account
from googleapiclient.discovery import build
from googleapiclient.errors import HttpError
from googleapiclient.http import MediaFileUpload

PACKAGE = "com.tippora.app"
LANG = "en-US"
ROOT = Path(__file__).resolve().parents[2]
STORE = ROOT / "store/android"
LIMITS = {"title": 30, "short_description": 80, "full_description": 4000}


def read(name: str) -> str:
    text = (STORE / "listing" / LANG / f"{name}.txt").read_text(encoding="utf-8").strip()
    if len(text) > LIMITS[name]:
        sys.exit(f"{name} is {len(text)} chars (max {LIMITS[name]})")
    return text


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("key")
    ap.add_argument("--email", required=True, help="public contact email for the listing")
    ap.add_argument("--website", help="optional public website")
    ap.add_argument("--dry-run", action="store_true", help="validate the edit without committing")
    args = ap.parse_args()

    creds = service_account.Credentials.from_service_account_file(
        args.key, scopes=["https://www.googleapis.com/auth/androidpublisher"]
    )
    edits = build("androidpublisher", "v3", credentials=creds, cache_discovery=False).edits()

    edit_id = edits.insert(packageName=PACKAGE, body={}).execute()["id"]
    kw = dict(packageName=PACKAGE, editId=edit_id)
    try:
        details = {"defaultLanguage": LANG, "contactEmail": args.email}
        if args.website:
            details["contactWebsite"] = args.website
        edits.details().patch(**kw, body=details).execute()
        print("details: contact email set, default language", LANG)

        edits.listings().update(
            **kw,
            language=LANG,
            body={
                "language": LANG,
                "title": read("title"),
                "shortDescription": read("short_description"),
                "fullDescription": read("full_description"),
            },
        ).execute()
        print("listing text: updated")

        images = {
            "icon": [STORE / "icon-512.png"],
            "featureGraphic": [STORE / "feature-graphic.png"],
            "phoneScreenshots": sorted((STORE / "phone").glob("*.png")),
        }
        for image_type, files in images.items():
            edits.images().deleteall(**kw, language=LANG, imageType=image_type).execute()
            for f in files:
                edits.images().upload(
                    **kw,
                    language=LANG,
                    imageType=image_type,
                    media_body=MediaFileUpload(str(f), mimetype="image/png"),
                ).execute()
            print(f"{image_type}: {len(files)} uploaded")

        if args.dry_run:
            edits.validate(**kw).execute()
            edits.delete(**kw).execute()
            print("dry run OK: edit validated and discarded")
        else:
            edits.commit(**kw).execute()
            print("committed")
    except HttpError as e:
        print("Play API error:", e.resp.status, e._get_reason(), file=sys.stderr)
        try:
            edits.delete(**kw).execute()
        except HttpError:
            pass
        sys.exit(1)


if __name__ == "__main__":
    main()
