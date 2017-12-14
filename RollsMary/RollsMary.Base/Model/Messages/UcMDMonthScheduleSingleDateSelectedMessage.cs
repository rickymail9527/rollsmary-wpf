using GalaSoft.MvvmLight.Messaging;
using System;

namespace RollsMary.Base.Model {

    public class UcMDMonthScheduleSingleDateSelectedMessage : MessageBase {
        public DateTime pCurrDate { get; set; }

        public Guid pGuid { get; set; }

    }
}