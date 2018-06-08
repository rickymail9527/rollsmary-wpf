using GalaSoft.MvvmLight.Messaging;

namespace RollsMary.Base.Model {
    public class UpdateSiteSignalRMessage : MessageBase {
        public string Address { get; set; }

        public char IsOnline { get; set; }
    }
}
