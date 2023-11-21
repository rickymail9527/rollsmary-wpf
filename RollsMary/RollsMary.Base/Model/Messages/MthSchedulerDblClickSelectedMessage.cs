using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.BaseService;

namespace RollsMary.Base.Model {

    public class MthSchedulerDblClickSelectedMessage : MessageBase {
        public GetCalendarInfoListResult model { get; set; }

        public string pActionType { get; set; }
    }
}