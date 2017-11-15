using GalaSoft.MvvmLight.Messaging;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Base.Model {

    public class PopupScheduleInfoMessage : MessageBase {

        public ActionType pActionType { get; set; }

    }
}