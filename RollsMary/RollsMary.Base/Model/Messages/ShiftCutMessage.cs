using GalaSoft.MvvmLight.Messaging;
using System;

namespace RollsMary.Base.Model {

    public class ShiftCutMessage : MessageBase {
        public bool IsLocalChange { get; set; }

        public DateTime? CurrentCompDate { get; set; }

        public char? CurrentCompShift { get; set; }

        public string UpdByName { get; set; }
    }
}