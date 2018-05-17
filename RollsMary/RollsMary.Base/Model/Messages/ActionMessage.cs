using GalaSoft.MvvmLight.Messaging;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Base.Model.Messages {

    public class ActionMessage : MessageBase {
        public object ActionData { get; set; }

        public ActionType Type { get; set; }

        public string MenuFunctionCd { get; set; }
    }
}