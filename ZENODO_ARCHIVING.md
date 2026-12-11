# Archiving this analytical pipeline with Zenodo

This repository is the reproducible analytical pipeline associated with a
manuscript prepared for *Ornithology*. It is not a published article. The
authors have approved the creator order in `CITATION.cff`, clearance of the
included data, and identified reviewer access for the initial submission.

## First-time account setup

1. Sign in or register at <https://zenodo.org/> using **Log in / Sign up → ORCID**.
2. In Zenodo, open the profile menu → **Linked accounts** → **Connect** beside
   GitHub. Complete GitHub's authorization page and return to Zenodo.
3. Open the profile menu → **GitHub** → **Sync now**. Find
   `leberhartphillips/bdot_moult` and enable its toggle. Refresh and verify that
   the repository is shown as connected. Do this before publishing a GitHub
   release. No Zenodo API token is needed for this route.

Zenodo's [account-linking](https://help.zenodo.org/docs/profile/linking-accounts/)
and [repository-enabling](https://help.zenodo.org/docs/vcs/enable-repository/)
instructions describe those screens.

## Prepare a release

1. Finish and review the analysis, data, saved fits, figure assets, README,
   `CITATION.cff`, and `LICENSE`. Keep the `.gitignore` allowlist aligned with
   the files that the release must contain. Check that the release tree has no
   credentials, unintended intermediate outputs, or uncleared material.
2. Update the version in `CITATION.cff` and commit the complete bundle to the
   default branch. For the planned sequence use `v0.1.0` for initial submission,
   `v0.2.0` for a revised submission, and `v1.0.0` for acceptance. Keep the
   release tag's numeric version equal to the CFF version.
3. Inspect the exact committed tree with `git ls-tree -r --long <commit>` and
   verify that all files in the Quarto input manifest are present. Check GitHub
   for an existing release or Zenodo record for this version before creating
   another one.
4. On GitHub, create a release from that exact default-branch commit. Use the
   matching tag, describe the manuscript stage, record the full commit SHA,
   summarize the archive contents, and state how to render the analysis. The
   enabled integration automatically sends the release to Zenodo.
5. In Zenodo's GitHub dashboard, wait for the release to be processed. Open the
   resulting record; check the archived files, title, creators, version,
   license, access, and DOI. Verify a download and the DOI in a signed-out
   browser session. Keep the GitHub release URL, commit SHA, Zenodo record URL,
   version-specific DOI, and concept DOI in the submission record.

Zenodo uses `CITATION.cff` for the integrated release. If `.zenodo.json` is
added later, Zenodo will use it *instead* of the CFF, so the two metadata files
must be checked together. See Zenodo's [metadata](https://help.zenodo.org/docs/vcs/describe-software/)
and [release-archiving](https://help.zenodo.org/docs/vcs/archive-software/vcs-upload/)
guides.

## Cite and share the correct version

The **version-specific DOI** identifies one archived release; use it in the
manuscript submission. The **concept DOI** points to the release series and can
resolve to a later version, so it does not identify the exact submitted code.
Do not put a guessed DOI into the manuscript. A DOI reserved for an unpublished
draft is not registered until publication.

For a revision, update the analysis and CFF version, perform the same audit,
then create a new GitHub release and cite its new version-specific DOI. Retain
the previous record for provenance. Do not upload the same release manually to
Zenodo after the GitHub integration has archived it.

If restricted reviewer access becomes necessary for a future submission, use a
separate Zenodo deposit instead of the native public-release path. Published
metadata remain public when files are restricted. From the record choose
**Share → Links → Can view** to create a view-only reviewer link; the permission
also covers future versions. A draft can use **Can preview draft**, but a
reserved draft DOI is not a registered, resolving DOI. Check any link in a
signed-out browser. If files are restricted until acceptance, review Zenodo's
file-visibility and version settings before making the relevant version public.
See Zenodo's [link-sharing](https://help.zenodo.org/docs/share/link-sharing/)
and [deposit](https://help.zenodo.org/docs/deposit/create-new-upload/) guides.

Keep the existing OSF project and DOI `10.17605/OSF.IO/5BAMV` intact. It is a
different archival object and must not be entered as the DOI of a new Zenodo
upload. If the records are linked later, choose an accurate *related identifier*
relationship after inspecting the OSF record's scope and metadata.
