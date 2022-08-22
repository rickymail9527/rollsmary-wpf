using GalaSoft.MvvmLight.Messaging;

namespace RollsMary.Base.Model {

    public class RemoveDynamicTypeMessage : MessageBase {
        public string pTypeKey { get; set; }
        private bool _ispopup = false;
        public bool pIsPopup { get { return _ispopup; } set { _ispopup = value; } }
    }
}