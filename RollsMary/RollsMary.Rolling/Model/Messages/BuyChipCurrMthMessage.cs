using System.ComponentModel;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using System;
using RollsMary.Share.Models;

namespace RollsMary.Rolling.Model {
    public class BuyChipCurrMthMessage : ModelBase {
        public string pLineGrp { get; set; }
        public int pCompNo { get; set; }
        public string pCageCodeIn { get; set; }
        public string pYearMth { get; set; }
        public string pCounterChipCode { get; set; }
        public string pShowType { get; set; }
    }
}
