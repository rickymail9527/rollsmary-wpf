using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.BaseService;

namespace RollsMary.Base.Model {

    public class PopupScheduleInfoOpenDialogMessage : MessageBase {

        public bool pIsShowDialog { get; set; }
        public GetCalendarInfoListResult model { get; set; }
        public string pActionType { get; set; }

    }
}