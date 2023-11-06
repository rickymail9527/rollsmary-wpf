using RollsMary.Share.Global.Constants;
using System;

namespace RollsMary.Share.Models.SMS {

    public class MultiCurrAmt {
        public string wCurrCode { get; set; }
        public decimal wAmount { get; set; }

        public int wSeq {
            get {
                if (wCurrCode == "VND")
                    wCurrCode = "DONG";

                return (int)Enum.Parse(typeof(Currency), wCurrCode);
            }
        }
    }
}
