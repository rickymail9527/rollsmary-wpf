using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

using GalaSoft.MvvmLight;

namespace RollsMary.CreditControl.Model {
    public class FilterDayModel {
		public int wFilterGrp { get; set; }
		public string wTitle { get; set; }
        public int wRecordCnt { get; set; }
        public decimal wPercentage { get; set; }
        public decimal wTotIOUAmountHKD { get; set; }
    }
}
