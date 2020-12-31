using GalaSoft.MvvmLight.Messaging;

namespace RollsMary.Base.Model {

    public class UpdateUserSettingsMessage : MessageBase {
        public string pUserID { get; set; }
    }
}