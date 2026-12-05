# sq: Spotlight search in plain English

`sq` turns an English request into a Spotlight query with a small fine-tuned language model, checks the query, runs it against your Mac's Spotlight index, and prints the files it finds. It's a single command-line tool: the model runs inside it on the GPU (MLX, through Metal). It needs no server, and nothing leaves your Mac apart from a one-time model download.

```
$ sq "Keynote decks with pitch in the name"
/Users/you/Documents/Q3 pitch.key

$ sq -n "photos taken in California last year"
kMDItemContentTypeTree == "public.image" && kMDItemContentCreationDate >= $time.this_year(-1) && kMDItemContentCreationDate < $time.this_year && kMDItemStateOrProvince == "*California*"cd
```

## Install

Requires Apple silicon and macOS 14 or later.

```
brew install randdvorak/sq/sq
sq --download-model          # optional; the first search downloads it otherwise
sq --setup-permissions       # answer macOS's privacy prompts once
```

The model (about 900 MB, checksum-verified) is stored in `~/Library/Application Support/sq/`. When an upgrade comes with a new model, the first search after it downloads the new one.

Or download `sq-<version>-arm64-macos.tar.gz` from the [releases](https://github.com/randdvorak/homebrew-sq/releases) page, unpack it, and symlink `sq` onto your PATH (keep `mlx.metallib` beside `sq`). A browser download is quarantined, so macOS asks you to confirm the first run.

## Usage

```
sq [options] "english request"
  -n, --query-only     print the query only, don't search
  -q, --show-query     print the query to stderr before the results
  --json               results as JSON: query, forced, count, results[path, name, contentType, modified, size],
                       photos[id, filename, mediaType, created, modified, width, height],
                       mail[url, sender, subject, received]
  --limit N            at most N results
  --in DIR             search only inside DIR (repeatable)
  --no-photos          don't search the Photos library
  --no-photos-content  match Photos by filename and metadata only, not by what's in the pictures
  --no-mail            don't ask Mail for messages
  --export DIR         copy matching photos/videos out of the Photos library into DIR and print their paths
  --query Q            run a Spotlight query you wrote yourself (checked, no model)
  --grammar            always generate under the grammar
  --model PATH         use another model folder
  --download-model     fetch the model now and exit
  --setup-permissions  ask for access to protected folders and disks, check Full Disk Access
  --version, -h
```

Exit codes: `0` ok (with or without results, like mdfind), `1` no valid query, `2` setup or usage error.

Paths go to stdout, one per line, so they pipe: `sq "PDFs from the IRS website" | xargs open`.

## Searching what's in your photos

Photo and video requests also search your Photos library. Ask for what's in the picture, and `sq` uses Photos' own search, which knows scenes and objects, text in pictures, people and places:

```
sq "photos of cats"
sq "photos with a receipt"
sq "videos of dogs from last year"
```

Matches print as `photos:<filename>`. Add `--export DIR` to copy them out as files, or `--json` for their ids and dates.

- The first such search asks whether `sq` may control Photos, and Photos opens if it isn't running.
- Results are close to what Photos' search box shows, but not identical. Photos' search also matches the start of longer words, so "cat" can find a photo of a page reading "Catalina". For words of four letters or fewer, `sq` checks each match with Apple's Vision framework and drops those. A few borderline matches can remain.
- Each word is searched on its own, and the results are combined with any dates, sizes or types in the request.
- Since 0.1.5 the model is trained on picture-content requests ("photos of my car", "pictures of cars", "videos of the dog from last summer"), so these reliably search what's in the picture. "Photos taken with my Canon" still means the camera make, which Photos can't check, so that one skips the library with a note.
- Right after Photos opens, its search can answer before the library has loaded. `sq` then repeats the search until two answers agree, so the first search after launch takes a few seconds longer.
- `--no-photos-content` matches photos by filename and metadata only.

Mail is searched by date, sender, subject and recipient, not by message text. Asking Mail for message bodies makes it unresponsive, so a request about message text skips Mail and prints a note.

## How it works

1. The model writes a Spotlight query for your request.
2. A checker verifies it: syntax, attribute names and value types, and file-type identifiers. Spotlight's own parser must accept it too. Names are matched through the index (`kMDItemDisplayName`), never with `kMDItemFSName`, because that makes Spotlight crawl the disk.
3. If the check fails, the model tries again under a grammar that only allows valid queries. That result is marked `grammar-forced, please check`.
4. The query runs through Spotlight's MDQuery API, and the matching paths are printed.
5. Spotlight doesn't index the files inside the Photos library. So for photo and video requests, `sq` also searches the library with PhotoKit, using the same dates, sizes, durations and names. Matches print as `photos:<filename>` after the files. Use `--export DIR` to get real files (iCloud originals are downloaded). Words for what's in a picture ("photos of cats", "photos with a receipt") go to Photos' own search, which knows scenes, objects, text in pictures, people and places; the first such search asks whether `sq` may control Photos. Short words also match longer ones in Photos' search ("cat" finds "Catalina"), so for words of four letters or fewer `sq` checks each match with Apple's Vision framework and drops pictures where the word only appears inside a longer word. `--no-photos-content` turns this off. A query with clauses Photos can't check, such as GPS, skips the library and says so.
6. Mail also keeps its messages out of Spotlight's file index. So for mail requests, `sq` asks Mail itself, through AppleScript, for messages by date received, subject, sender or recipient. It doesn't search message text, because asking Mail for message bodies makes Mail unresponsive; a request about message text skips Mail with a note. Each match prints as a line of three tab-separated fields: a `message://` link that opens the message in Mail, the sender, and the subject (`cut -f1 | xargs open`). Mail is started if it isn't running.

On 667 held-out test requests, 97% of the queries were equivalent to the reference query. A request takes about 0.4 s with the model loaded; one command, including loading the model, takes under a second.

## Privacy permissions

macOS hides Spotlight results from folders and disks a program hasn't been allowed to read, so `sq` asks for access itself:

- `sq --setup-permissions` runs once on your first interactive search. It triggers macOS's prompts for Desktop, Documents, Downloads, iCloud Drive and external or network disks, and prints what's allowed.
- **Photos**: the first photo search, or `--setup-permissions`, asks for Photos access. To turn it on later: System Settings > Privacy & Security > Photos > sq.
- **Mail** and **Photos' search**: the first mail search, and the first search for what's in your photos, ask whether `sq` may control Mail or Photos. To turn it on later: System Settings > Privacy & Security > Automation > sq.
- **Full Disk Access** (Messages, Safari data) can't be requested with a prompt. `sq` checks for it, opens System Settings > Privacy & Security > Full Disk Access, and shows the `sq` binary in Finder so you can add it.
- Prompts and grants belong to `sq` itself. Set `SQ_OWN_PERMISSIONS=0` to use your terminal app's permissions instead.
- This build is ad-hoc signed, so macOS treats each new version as a new program and asks again after an upgrade.

## Settings

| | |
|---|---|
| `$SQ_HOME` | data folder (default `~/Library/Application Support/sq/`) |
| `$SQ_MODEL` / `--model` | use a different model folder |
| `$SQ_MODEL_URL`, `$SQ_MODEL_SHA256` | download the model from somewhere else (`https://` or `file://`) |

## Licence

sq is © 2026 Rand Dvorak, MIT licensed (see `LICENSE`). It includes MLX (MIT). The model is a fine-tuned Qwen2.5-Coder-1.5B-Instruct (Apache 2.0). See `THIRD_PARTY_NOTICES.md` and `licenses/`.

This repository distributes compiled releases and the Homebrew formula.
