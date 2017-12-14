using GalaSoft.MvvmLight.Messaging;
using System;

namespace RollsMary.Base.Model {

    public class MDMthSchedulerSelectionChangedMessage : MessageBase {

        public DateTime wStartDate { get; set; }

        public Guid pGuid { get; set; }

    }
}