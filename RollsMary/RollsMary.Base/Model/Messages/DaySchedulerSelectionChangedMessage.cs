using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.BaseService;

namespace RollsMary.Base.Model {

    public class DaySchedulerSelectionChangedMessage : MessageBase {
        public GetCalendarInfoByDateResult model { get; set; }
    }
}