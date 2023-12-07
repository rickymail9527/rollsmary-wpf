using GalaSoft.MvvmLight.Messaging;

namespace RollsMary.Base.Model {

    public class UpdateSysTableMessage : MessageBase {
        public string pItemCode { get; set; }
    }
}