# Following AntiGem

Aura-Code is a fork of [AntiGem](https://github.com/antigem/antigem). Every day `.github/workflows/antigem-sync.yml`:

1. looks for a new stable or beta version of AntiGem (no alphas),
2. merges it as one commit and puts the Aura-Code name back (`merge.sh`, `rebrand.py`),
3. builds the APK and runs every test, without access to any secret,
4. signs the APK, pushes the commit to `standalone` and publishes the release the app updates from.

If any step fails, nothing is pushed or published. It publishes only from `standalone`; on a `feature/` branch that
changes these files it runs steps 1 to 3 as a test.

**Signing key:** set the repository secret `SIGNING_PASSPHRASE` (20 characters or more, kept safe for good). The next
"Debug Build" run stores the key, encrypted, in `.github/signing/`. Never change the secret or delete that file: installed
apps could not be updated any more.

**Never press "Sync fork → Discard commits" on GitHub:** it replaces Aura-Code with AntiGem.

**A merge by hand,** when the job says both sides changed the same place (the commit and version are in its log):

```sh
git fetch https://github.com/antigem/antigem.git refs/tags/v2.1.0:refs/antigem/version
scripts/antigem_sync/merge.sh refs/antigem/version 2.1.0             # then fix the files it lists
scripts/antigem_sync/merge.sh --finish refs/antigem/version 2.1.0
```
