"""Check production Manga Hub logic; optionally create original CBZ/PDF UI fixtures.

Example: python3 Tests/run-mangahub-checks.py --fixture-directory /tmp/comicport-manga-new
Launch a DEBUG app with COMICPORT_TEST_LIBRARY set to that directory. Remove the
launch environment override afterwards to return to the user's library.
"""
from pathlib import Path
import argparse
import subprocess
import tempfile

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--fixture-directory', type=Path)
args = parser.parse_args()
if args.fixture_directory and args.fixture_directory.exists():
    parser.error('Use a new fixture directory; existing data will not be overwritten.')
root = Path(__file__).resolve().parent.parent
with tempfile.TemporaryDirectory(prefix='comicport-manga-checks-') as directory:
    temp = Path(directory)
    def run(files, binary_name, arguments=()):
        binary = temp / binary_name
        subprocess.run(['xcrun', 'swiftc', '-module-cache-path', str(temp/'modules'),
                        *[str(root/file) for file in files], '-o', str(binary)], check=True)
        subprocess.run([str(binary), *map(str, arguments)], check=True)
    run(['PanelReader/Models.swift', 'PanelReader/SeriesSystem.swift',
         'PanelReader/LocalComicDatabase.swift', 'PanelReader/ReaderSettings.swift',
         'Tests/MangaHubChecks.swift'], 'checks')
    run(['PanelReader/Models.swift', 'PanelReader/SeriesSystem.swift',
         'PanelReader/LocalComicDatabase.swift', 'PanelReader/ReaderSettings.swift',
         'Tests/MangaHubActivityChecks.swift'], 'activity-checks')
    if args.fixture_directory:
        run(['PanelReader/Models.swift', 'PanelReader/ReaderSettings.swift',
             'Tests/MangaHubFixtures.swift'], 'fixtures', [args.fixture_directory.resolve()])
