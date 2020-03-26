using RollsMary.Share.Global.Constants;
using System;

namespace RollsMary.Share.Models {

    public class MultiCurrAmtModel {
        public string wCurrCode { get; set; }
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