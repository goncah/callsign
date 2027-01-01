# Contributing

Thanks for your interest in the sign. You don't need to write code to help: a photo of your print and the settings you used are the most useful contribution of all.

By taking part you agree to follow the [code of conduct](CODE_OF_CONDUCT.md).

## Ways to help

- **Show your print.** Open a [print report](../../issues/new?template=print_report.md), whether it went well or not.
- **Report a problem** in a [bug report](../../issues/new?template=bug_report.md).
- **Suggest an improvement** in a [feature request](../../issues/new?template=feature_request.md).
- **Send a fix** as a pull request. For anything larger than a small fix, please open an issue first.

If you only want a sign with your own callsign, you don't need a pull request: see [Make it yours](README.md#make-it-yours).

## Changing the model

1. Fork the repository and create a branch.
2. Edit `callsign.scad`. Use the parameters at the top where you can, rather than new numbers further down.
3. Try a short and a long callsign, for example `W1AW` and `EA8/CT7BUW`, and every picture.
4. Run `print/build.sh` **without a callsign**, so that the files in `print/` keep the default one. Then run `print/check.sh`, and `test/run.sh`, which needs only Docker or Podman. Every test must say `ok`.
5. Commit the updated files in `print/` together with the model. If the look changed, run `docs/render.sh` too.

The sign must print **without supports** and with **one filament change**.

`docs/render.scad` repeats the depth and the leaning angle, and the README repeats the layer of the colour change. Update them if you change those defaults.

## Pull requests

- Keep each pull request to one subject.
- Say what you printed or tested, and what you didn't.
- Add a line under "Unreleased" at the top of the [changelog](CHANGELOG.md). Add that heading if it is not there.

## Licence

Contributions are published under the same terms as the project: [CC BY-SA 4.0](LICENSE) for the design and documentation, [MIT](LICENSE-CODE.md) for the scripts.
