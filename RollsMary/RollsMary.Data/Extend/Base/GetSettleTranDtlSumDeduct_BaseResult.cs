using RollsMary.Share.Resources;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.BaseContext {

    public partial class GetSettleTranDtlSumDeduct_BaseResult {
		string _formatString = "#,###;-#,###";

		[DataMember]
        public string wFxRateStr
		{
            get {
				if (wProcessType == "積分折現" || wProcessType == "調配佣金" || wProcessType == "調配積分") {
					return "";
				} else {
					return (wCurrCode) + (" 1 : ") + (wSettleCurrCode) + (" ") + (wFxRate ?? 1).ToString("#,##0.######");
				}
			}
			set {; }
        }
		
		[DataMember]
		public string wIsCardExpStr {
			get {
				if (wIsCardExp == 'Y') {
					return "*";
				} else {
					return "";
				}
			}
			set {; }
		}

		[DataMember]
		public string wMacau_HKD_ShareStr {
			get {
				if (wIsCardExp == 'Y' && wMacau_HKD_Share != 0) {
					return (wMacau_HKD_Share ?? 0).ToString(_formatString) + " *";
				} else {
					return (wMacau_HKD_Share ?? 0).ToString(_formatString);
				}
			}
			set {; }
		}

		[DataMember]
		public string wMacau_HKD_NonShareStr {
			get {
				if (wIsCardExp == 'Y' && wMacau_HKD_NonShare != 0) {
					return (wMacau_HKD_NonShare ?? 0).ToString(_formatString) + " *";
				} else {
					return (wMacau_HKD_NonShare ?? 0).ToString(_formatString);
				}
			}
			set {; }
		}

		[DataMember]
		public string wMacau_CNY_ShareStr {
			get {
				if (wIsCardExp == 'Y' && wMacau_CNY_Share != 0) {
					return (wMacau_CNY_Share ?? 0).ToString(_formatString) + " *";
				} else {
					return (wMacau_CNY_Share ?? 0).ToString(_formatString);
				}
			}
			set {; }
		}

		[DataMember]
		public string wMacau_CNY_NonShareStr {
			get {
				if (wIsCardExp == 'Y' && wMacau_CNY_NonShare != 0) {
					return (wMacau_CNY_NonShare ?? 0).ToString(_formatString) + " *";
				} else {
					return (wMacau_CNY_NonShare ?? 0).ToString(_formatString);
				}
			}
			set {; }
		}

		[DataMember]
		public string wPhilips_PHPStr {
			get {
				if (wIsCardExp == 'Y' && wPhilips_PHP != 0) {
					return (wPhilips_PHP ?? 0).ToString(_formatString) + " *";
				} else {
					return (wPhilips_PHP ?? 0).ToString(_formatString);
				}
			}
			set {; }
		}

		[DataMember]
		public string wPhilips_HKDStr {
			get {
				if (wIsCardExp == 'Y' && wPhilips_HKD != 0) {
					return (wPhilips_HKD ?? 0).ToString(_formatString) + " *";
				} else {
					return (wPhilips_HKD ?? 0).ToString(_formatString);
				}
			}
			set {; }
		}

		[DataMember]
		public string wPhilips_CNYStr {
			get {
				if (wIsCardExp == 'Y' && wPhilips_CNY != 0) {
					return (wPhilips_CNY ?? 0).ToString(_formatString) + " *";
				} else {
					return (wPhilips_CNY ?? 0).ToString(_formatString);
				}
			}
			set {; }
		}

		[DataMember]
		public string wAust_AUDStr {
			get {
				if (wIsCardExp == 'Y' && wAust_AUD != 0) {
					return (wAust_AUD ?? 0).ToString(_formatString) + " *";
				} else {
					return (wAust_AUD ?? 0).ToString(_formatString);
				}
			}
			set {; }
		}

		[DataMember]
		public string wAust_HKDStr {
			get {
				if (wIsCardExp == 'Y' && wAust_HKD != 0) {
					return (wAust_HKD ?? 0).ToString(_formatString) + " *";
				} else {
					return (wAust_HKD ?? 0).ToString(_formatString);
				}
			}
			set {; }
		}

		[DataMember]
		public string wAust_CNYStr {
			get {
				if (wIsCardExp == 'Y' && wAust_CNY != 0) {
					return (wAust_CNY ?? 0).ToString(_formatString) + " *";
				} else {
					return (wAust_CNY ?? 0).ToString(_formatString);
				}
			}
			set {; }
		}

		[DataMember]
		public string wKorea_KRWStr {
			get {
				if (wIsCardExp == 'Y' && wKorea_KRW != 0) {
					return (wKorea_KRW ?? 0).ToString(_formatString) + " *";
				} else {
					return (wKorea_KRW ?? 0).ToString(_formatString);
				}
			}
			set {; }
		}

		[DataMember]
		public string wKorea_CNYStr {
			get {
				if (wIsCardExp == 'Y' && wKorea_CNY != 0) {
					return (wKorea_CNY ?? 0).ToString(_formatString) + " *";
				} else {
					return (wKorea_CNY ?? 0).ToString(_formatString);
				}
			}
			set {; }
		}

	}
}