using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.BaseService;
using System;

namespace RollsMary.Base.Model {

    public class WeekSchedulerSelectionChangedMessage : MessageBase {
        public GetCalendarInfoListResult model { get; set; }
        public DateTime wStartDate { get; set; }
    }
}