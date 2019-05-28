using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.SignalR_PitPad.Helper {
    public enum LogType {
        Trace,
        Debug,
        Info,
        Warn,
        Error,
        Fatal
    }

    public enum LogFile {
        DataChanged,
        QNData,
        Connect,
        Info,
        Error
    }

    public enum ConnectedType {
        Connected,
        Disconnected
    }
}
