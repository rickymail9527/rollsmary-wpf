using RollsMary.Share.Resources;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.OthersContext {

	public partial class GetMDCashAgentInfoResult {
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
	}
}