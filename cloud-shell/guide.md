# Connect Google Cloud to CoverOps

About 2 minutes. CoverOps gets **read-only** access to one project. No key is made, and nothing in your project changes.

## 1. Start the script

Press the small terminal icon on the box below, then press **Enter**. If Google asks you to authorize Cloud Shell, press **Authorize**: the script needs it to list your projects.

```bash
bash connect.sh
```

You can read the whole script first: it is the file <walkthrough-editor-open-file filePath="connect.sh">connect.sh</walkthrough-editor-open-file>.

## 2. Choose the project

The script lists your projects. Type the number of the one CoverOps should read, and press **Enter**. It takes about a minute.

## 3. Copy the last line

Copy the line that starts with `projects/` and paste it into CoverOps. That is all.

If a step fails, run the script again: it is safe to repeat. To take the access back later, delete the service account `coverops-reader` in **IAM & Admin, Service accounts**.
