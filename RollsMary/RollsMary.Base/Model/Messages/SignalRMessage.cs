using GalaSoft.MvvmLight.Messaging;

namespace RollsMary.Base.Model {

    public class SignalRMessage : MessageBase {

        public enum SignalRMessageType {
            ERROR = 0,
            CONNECTION_STATE_CHANGED
        }

        public SignalRMessageType Type { get; set; }

        public bool IsConnected { get; set; }
    }
}