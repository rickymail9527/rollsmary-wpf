using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.ReportContext {

    public partial class GetSettleTranDtlSumDeduct_ReportResult {
        string _formatString = "#,###;-#,###";

        [DataMember]
        public string wFxRateStr {
            get {
                if (wProcessType == "調配佣金" || wProcessType == "調配積分" || wProcessType == "積分折現" || wProcessType == "已過期月息積分" || wProcessType == "已過期電投積分") {
                    return "";
                } else {
                    return (wCurrCode) + (" 1 : ") + (wSettleCurrCode) + (" ") + (wFxRate ?? 1).ToString("#,##0.######");
                }
            }
            set {; }
        }

        [DataMember]
        public string wHeaderStr {
            get {
                if (wProcessType == "調配佣金") {
                    return wProcessType + "²";
                } else if (wProcessType == "調配積分") {
                    return wProcessType + "³";
                } else if (wProcessType == "積分折現") {
                    return "積分折現";
                } else if (wProcessType == "已過期月息積分") {
                    return "已過期月息積分";
                } else if (wProcessType == "已過期電投積分") {
                    return "已過期電投積分";
                } else {
                    return "";
                }
            }
            set {; }
        }

        [DataMember]
        public string wEngHeaderStr {
            get {
                if (wProcessType == "調配佣金") {
                    return "Dispatch Commission²";
                } else if (wProcessType == "調配積分") {
                    return "Dispatch Points³";
                } else if (wProcessType == "積分折現") {
                    return "Point to Cash";
                } else if (wProcessType == "已過期月息積分") {
                    return "Month Int. Point Expire";
                } else if (wProcessType == "已過期電投積分") {
                    return "Telebet Point Expire";
                } else {
                    return "";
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
        public string wMacau_HKD_WynnShareStr {
            get {
                if (wIsCardExp == 'Y' && wMacau_HKD_WynnShare != 0) {
                    return (wMacau_HKD_WynnShare ?? 0).ToString(_formatString) + " *";
                } else {
                    return (wMacau_HKD_WynnShare ?? 0).ToString(_formatString);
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
        public string wMacau_CNY_WynnShareStr {
            get {
                if (wIsCardExp == 'Y' && wMacau_CNY_WynnShare != 0) {
                    return (wMacau_CNY_WynnShare ?? 0).ToString(_formatString) + " *";
                } else {
                    return (wMacau_CNY_WynnShare ?? 0).ToString(_formatString);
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
        public string wPhilips_TWDStr {
            get {
                if (wIsCardExp == 'Y' && wPhilips_TWD != 0) {
                    return (wPhilips_TWD ?? 0).ToString(_formatString) + " *";
                } else {
                    return (wPhilips_TWD ?? 0).ToString(_formatString);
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

        [DataMember]
        public string wVietnam_HKDStr {
            get {
                if (wIsCardExp == 'Y' && wVietnam_HKD != 0) {
                    return (wVietnam_HKD ?? 0).ToString(_formatString) + " *";
                } else {
                    return (wVietnam_HKD ?? 0).ToString(_formatString);
                }
            }
            set {; }
        }

        [DataMember]
        public string wVietnam_CNYStr {
            get {
                if (wIsCardExp == 'Y' && wVietnam_CNY != 0) {
                    return (wVietnam_CNY ?? 0).ToString(_formatString) + " *";
                } else {
                    return (wVietnam_CNY ?? 0).ToString(_formatString);
                }
            }
            set {; }
        }

        [DataMember]
        public string wCambodia_HKDStr {
            get {
                if (wIsCardExp == 'Y' && wCambodia_HKD != 0) {
                    return (wCambodia_HKD ?? 0).ToString(_formatString) + " *";
                } else {
                    return (wCambodia_HKD ?? 0).ToString(_formatString);
                }
            }
            set {; }
        }

        [DataMember]
        public string wCambodia_CNYStr {
            get {
                if (wIsCardExp == 'Y' && wCambodia_CNY != 0) {
                    return (wCambodia_CNY ?? 0).ToString(_formatString) + " *";
                } else {
                    return (wCambodia_CNY ?? 0).ToString(_formatString);
                }
            }
            set {; }
        }

        [DataMember]
        public string wCambodia_USDStr {
            get {
                if (wIsCardExp == 'Y' && wCambodia_USD != 0) {
                    return (wCambodia_USD ?? 0).ToString(_formatString) + " *";
                } else {
                    return (wCambodia_USD ?? 0).ToString(_formatString);
                }
            }
            set {; }
        }
    }
}