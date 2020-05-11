using GalaSoft.MvvmLight.Messaging;

namespace RollsMary.Base.Model {

    public class ProfileReturnMessage : MessageBase {
        public string pMessage { get; set; }
    }
}