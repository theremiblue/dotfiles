pragma Singleton

import Quickshell
import Quickshell.Io
import QtQml

Singleton {
    id: root

    function run(command, callback, env) {
        const proc = commandProcess.createObject(root);
        proc.callback = callback;
        if (env) {
            proc.environment = env;
        }
        proc.exec(command);
    }

    Component {
        id: commandProcess

        Process {
            id: proc

            property var callback: null

            stdout: StdioCollector {
                id: stdoutCollector
            }

            stderr: StdioCollector {
                id: stderrCollector
            }

            onExited: code => {
                if (proc.callback) {
                    proc.callback({
                        success: code === 0,
                        output: stdoutCollector.text,
                        errorOutput: stderrCollector.text
                    });
                }

                proc.destroy();
            }
        }
    }
}
