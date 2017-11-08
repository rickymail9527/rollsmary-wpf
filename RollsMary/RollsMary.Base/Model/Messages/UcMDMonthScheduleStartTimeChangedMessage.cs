using GalaSoft.MvvmLight.Messaging;
using System;

namespace RollsMary.Base.Model {

    public class UcMDMonthScheduleStartTimeChangedMessage : MessageBase {
        public DateTime pStartTime { get; set; }

        public bool pIsSelectedDateChaged { get; set; }


    }
}