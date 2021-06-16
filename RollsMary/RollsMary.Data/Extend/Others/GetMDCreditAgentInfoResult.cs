using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.OthersContext {

    public partial class GetMDCreditAgentInfoResult {

		private decimal _wCurTotRollinAmt = 0;
		[DataMember]
		public decimal wCurTotRollinAmt {
			get { return (wCurCashRolling ?? 0 + wCurMarkerRolling ?? 0 + wCurCNYRolling ?? 0 + wCurOperateRolling ?? 0); }
			set { _wCurTotRollinAmt = value; }
		}

		private decimal _wCurMthRollingMultiple = 0;
        [DataMember]
        public decimal wCurMthRollingMultiple {
            get { return (wCurTotRollinAmt / wCredit_Sum ?? 0); }
            set { _wCurMthRollingMultiple = value; }
        }
		
		private decimal _wPrevTotRollinAmt = 0;
		[DataMember]
		public decimal wPrevTotRollinAmt {
			get { return (wPrevCashRolling ?? 0 + wPrevMarkerRolling ?? 0 + wPrevCNYRolling ?? 0 + wPrevOperateRolling ?? 0); }
			set { _wPrevTotRollinAmt = value; }
		}

		private decimal _wPrevMthRollingMultiple = 0;
		[DataMember]
        public decimal wPrevMthRollingMultiple {
            get { return (wPrevTotRollinAmt / wCredit_Sum ?? 0); }
            set { _wPrevMthRollingMultiple = value; }
		}

		private string _wCurMthRollingMultipleStr = "";
		[DataMember]
		public string wCurMthRollingMultipleStr {
			get { return (wCurMthRollingMultiple).ToString(ConstantString.STR_AMT_FORMAT_SHORT) + "%"; }
			set { _wCurMthRollingMultipleStr = value; }
		}

		private string _wPrevMthRollingMultipleStr = "";
		[DataMember]
		public string wPrevMthRollingMultipleStr {
			get { return (wPrevMthRollingMultiple).ToString(ConstantString.STR_AMT_FORMAT_SHORT) + "%" ; }
			set { _wPrevMthRollingMultipleStr = value; }
		}

		private int _wLastInDateCount = 0;
		[DataMember]
		public int wLastInDateCount {
			get {
				if (wLastInDateTime == null) {
					return -1;
				} else {
					return ((int)(DateTime.UtcNow.AddHours(8) - (DateTime)wLastInDateTime).TotalDays);
				}
			}
			set { _wLastInDateCount = value; }
		}

		private string _wLastInDateCountStr = "";
		[DataMember]
		public string wLastInDateCountStr {
			get {
				if (wLastInDateTime == null) {
					return "-";
				} else {
					return wLastInDateCount.ToString() + Lang.txtday;
				}
			}
			set { _wLastInDateCountStr = value; }
		}

		private int _wLastContactDateCount = 0;
		[DataMember]
		public int wLastContactDateCount {
			get {
				if (wLastContactDateTime == null) {
					return -1;
				} else {
					return ((int)(DateTime.UtcNow.AddHours(8) - (DateTime)wLastContactDateTime).TotalDays);
				}
			}
			set { _wLastContactDateCount = value; }
		}

		private string _wLastContactDateCountStr = "";
		[DataMember]
		public string wLastContactDateCountStr {
			get {
				if (wLastContactDateTime == null) {
					return "-";
				} else {
					return wLastContactDateCount.ToString() + Lang.txtday;
				}
			}
			set { _wLastContactDateCountStr = value; }
		}

		private bool _vis_GiftRedemption = true;
		[DataMember]
		public bool vis_GiftRedemption {
			get { return _vis_GiftRedemption; }
			set { _vis_GiftRedemption = value; }
		}


		private bool _vis_RollingMultipleUp = false;
		[DataMember]
		public bool vis_RollingMultipleUp {
			get { return (wCurMthRollingMultiple - wPrevMthRollingMultiple) > 0; }
			set { _vis_RollingMultipleUp = value; }
		}

		private bool _vis_RollingMultipleDown = false;
		[DataMember]
		public bool vis_RollingMultipleDown {
			get { return (wCurMthRollingMultiple - wPrevMthRollingMultiple) < 0; }
			set { _vis_RollingMultipleDown = value; }
		}

		private bool _vis_RollingMultipleLevel = false;
		[DataMember]
		public bool vis_RollingMultipleLevel {
			get { return (wCurMthRollingMultiple - wPrevMthRollingMultiple) == 0; }
			set { _vis_RollingMultipleLevel = value; }
		}

	}
}