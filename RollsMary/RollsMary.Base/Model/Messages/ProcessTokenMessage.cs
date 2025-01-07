using System;
using GalaSoft.MvvmLight.Messaging;

namespace RollsMary.Base.Model {
    public class ProcessTokenMessage : MessageBase {
        public int ExpireDays { get; set; }
        public DateTimeOffset ExpireDate { get; set; }
        public bool IsDue { get; set; }
    }
}
