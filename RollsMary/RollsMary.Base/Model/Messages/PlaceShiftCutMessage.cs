using GalaSoft.MvvmLight.Messaging;
using System;

namespace RollsMary.Base.Model {

    public class PlaceShiftCutMessage : MessageBase {
        public bool IsLocalChange { get; set; }

        public DateTime? CurrentCompDate { get; set; }

        public string UpdByName { get; set; }
    }
}