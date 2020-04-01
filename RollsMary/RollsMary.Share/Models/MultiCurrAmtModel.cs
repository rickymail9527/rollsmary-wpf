using RollsMary.Share.Global.Constants;
using System;

namespace RollsMary.Share.Models {

    public class MultiCurrAmtModel {
        public string wCurrCodeDisplay { get; private set; }

        public string _wCurrCode { get; set; }
        public string wCurrCode { get { return _wCurrCode; } set { _wCurrCode = value; wCurrCodeDisplay = _wCurrCode?.ToSMSLvl3Tag(); } }
        public decimal wAmount { get; set; }
        public string wLocationCName { get; set; }
        public string wLocationEName { get; set; }

        public int wSeq {
            get {
                return (int)Enum.Parse(typeof(Currency), wCurrCode);
            }
        }
    }
}