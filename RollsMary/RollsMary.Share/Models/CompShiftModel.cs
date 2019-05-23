using RollsMary.Share.Global.Constants;
using System;

namespace RollsMary.Share.Models {

    public class CompShiftModel {
        public DateTime wDate { get; set; }

        public char wShift { get; set; }

        public DateTime wStartDateTime { get; set; }

        public DateTime wEndDateTime { get; set; }

        [System.ComponentModel.ReadOnly(true)]
        public string wDateShift { get { return string.Format("{0} ({1})", wDate.ToString(ConstantString.STR_DATE), wShift); } }
    }
}