using GalaSoft.MvvmLight.Messaging;

namespace RollsMary.Base.Model {

    public class PopupUpdateTitleMessage : MessageBase {
        public string pPageTitle { get; set; }
    }
}