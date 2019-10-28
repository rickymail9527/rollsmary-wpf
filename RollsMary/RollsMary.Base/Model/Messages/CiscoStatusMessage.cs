using GalaSoft.MvvmLight.Messaging;
using System;

namespace RollsMary.Base.Model {

    public class CiscoStatusMessage : MessageBase {
        private bool __isHandled = false;
        private bool __isStatusMonitor = false;

        public DateTime StatusDateTime { get; set; }
        public string Status { get; set; }
        public string Message { get; set; }
        public string Guid { get; set; }
        public string TelExt { get; set; }
        public string PIN { get; set; }
        public bool IsStatusMonitor { get { return __isStatusMonitor; } set { __isStatusMonitor = value; } }
        public bool IsHandled { get { return __isHandled; } set { __isHandled = value; } }
    }
}