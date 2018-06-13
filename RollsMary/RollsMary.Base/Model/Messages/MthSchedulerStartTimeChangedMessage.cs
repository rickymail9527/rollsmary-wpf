using GalaSoft.MvvmLight.Messaging;
using System;

namespace RollsMary.Base.Model {

    public class MthSchedulerStartTimeChangedMessage : MessageBase {
        public DateTime pStartTime { get; set; }

    }
}