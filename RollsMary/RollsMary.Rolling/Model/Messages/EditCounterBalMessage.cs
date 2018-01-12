using System.ComponentModel;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using System;
using RollsMary.Share.Models;


namespace RollsMary.Rolling.Model {
    public class EditCounterBalMessage: ModelBase {
        public long RowId { get; set; }
        public char pActionType { get; set; }
        public string rTranNo { get; set; }
        public string pFatherType { get; set; }
        public bool pCheckCurrCode { get; set; }
        public string pChipCode { get; set; }
    }
}
