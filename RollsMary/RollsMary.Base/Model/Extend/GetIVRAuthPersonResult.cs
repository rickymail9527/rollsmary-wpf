using RollsMary.Share.Global;
using System.Windows;

namespace RollsMary.Base.BaseService {

    public partial class GetIVRAuthPersonResult {
        private string __wIVRMethod = "";
        private CiscoStatus __wCiscoStatus = new CiscoStatus() { wStatusCode = "1000", wInOutType = CiscoInOutType.Out }; //Default Cisco Status is Hangup
        private bool __wIsCurrAuthPerson;
        private bool __wIsDialing = false;
        private string __wAppSIPStatus = "N";

        public string wIVRMethod {
            get { return __wIVRMethod; }
            set {
                __wIVRMethod = value;
                RaisePropertyChanged("wVisDial");
                RaisePropertyChanged("wVisRedial");
                RaisePropertyChanged("wVisAPPSDial");
            }
        }

        public bool wIsCurrAuthPerson {
            get { return __wIsCurrAuthPerson; }
            set {
                __wIsCurrAuthPerson = value;
                RaisePropertyChanged("wAllowDial");
                RaisePropertyChanged("wAllowRedial");
                RaisePropertyChanged("wAllowAPPSDial");
                RaisePropertyChanged("wVisDial");
                RaisePropertyChanged("wVisRedial");
                RaisePropertyChanged("wVisAPPSDial");
            }
        }

        public CiscoStatus wCiscoStatus {
            get { return __wCiscoStatus ?? new CiscoStatus() { wStatusCode = "1000", wInOutType = CiscoInOutType.Out }; }
            set {
                __wCiscoStatus = value;
                RaisePropertyChanged("wAllowDial");
                RaisePropertyChanged("wAllowRedial");
                RaisePropertyChanged("wAllowAPPSDial");
                RaisePropertyChanged("wVisDial");
                RaisePropertyChanged("wVisRedial");
                RaisePropertyChanged("wVisAPPSDial");
            }
        }

        public bool wIsDialing {
            get { return __wIsDialing; }
            set {
                __wIsDialing = value;
                RaisePropertyChanged("wAllowDial");
                RaisePropertyChanged("wAllowRedial");
                RaisePropertyChanged("wAllowAPPSDial");
            }
        }

        public bool wAllowDial {
            get {
                //return __wIsCurrAuthPerson
                //        && (
                //                SysInfo.CiscoOut == null
                //                || wAgentCodeIn != SysInfo.CiscoOut.AgentCodeIn
                //                || wDialCode != SysInfo.CiscoOut.CountryCode
                //                || wTel != SysInfo.CiscoOut.TelNo
                //            )
                //        && wCiscoStatus.wStatusCode != "1200";

                return __wIsCurrAuthPerson
                       && (
                                SysInfo.CiscoOut == null
                                || wAgentCodeIn != SysInfo.CiscoOut.AgentCodeIn
                                || wDialCode != SysInfo.CiscoOut.CountryCode
                                || wTel != SysInfo.CiscoOut.TelNo
                            )
                       && (wCiscoStatus.wStatusCode == "1000"
                           || wCiscoStatus.wStatusCode == "1190"
                       )
                       && !wIsDialing
                       && wIsEnableCallPeriod == "Y";
            }
        }

        public bool wAllowRedial {
            get {
                return __wIsCurrAuthPerson
                       && (
                                SysInfo.CiscoOut != null
                                && wAgentCodeIn == SysInfo.CiscoOut.AgentCodeIn
                                && wDialCode == SysInfo.CiscoOut.CountryCode
                                && wTel == SysInfo.CiscoOut.TelNo
                            )
                       && (
                            wCiscoStatus.wStatusCode == "1000"
                       )
                       && !wIsDialing
                       && wIsEnableCallPeriod == "Y";
            }
        }

        public Visibility wVisDial {
            get {
                return __wIVRMethod == "TEL"
                        && (
                            (
                                SysInfo.CiscoOut == null
                                || wAgentCodeIn != SysInfo.CiscoOut.AgentCodeIn
                                || wDialCode != SysInfo.CiscoOut.CountryCode
                                || wTel != SysInfo.CiscoOut.TelNo
                            )
                            && wCiscoStatus.wInOutType == CiscoInOutType.Out
                        )
                        ? Visibility.Visible : Visibility.Collapsed;
            }
        }

        public Visibility wVisRedial {
            get {
                return __wIVRMethod == "TEL"
                        && (
                            (
                                SysInfo.CiscoOut != null
                                && wAgentCodeIn == SysInfo.CiscoOut.AgentCodeIn
                                && (
                                    (SysInfo.CiscoOut.IsAppSIP && wSIPNumber == SysInfo.CiscoOut.TelNo) ||
                                    (SysInfo.CiscoOut.IsAppSIP == false && wDialCode == SysInfo.CiscoOut.CountryCode && wTel == SysInfo.CiscoOut.TelNo)
                                   )
                            )
                            && __wCiscoStatus.wInOutType == CiscoInOutType.Out
                        )
                        ? Visibility.Visible : Visibility.Collapsed;
            }
        }

        public string wAppSIPStatus {
            get { return __wAppSIPStatus; }
            set {
                __wAppSIPStatus = value;
                RaisePropertyChanged("wAppSIPStatus");
                RaisePropertyChanged("wAllowAPPSDial");
            }
        }

        public bool wAllowAPPSDial {
            get {
                return __wIsCurrAuthPerson
                       && (
                                SysInfo.CiscoOut == null
                                || wAgentCodeIn != SysInfo.CiscoOut.AgentCodeIn
                                || wSIPNumber != SysInfo.CiscoOut.TelNo
                            )
                       && (wCiscoStatus.wStatusCode == "1000"
                           || wCiscoStatus.wStatusCode == "1190"
                       )
                       && !wIsDialing
                       && !string.IsNullOrEmpty(wSIPNumber)
                       && wAppSIPStatus == "A";
            }
        }

        public Visibility wVisAPPSDial {
            get {
                if (wVisDial == Visibility.Visible && SysInfo.GetLoginInfoSysParam("IS_ENABLE_IVR_APPSIP", "") == "Y") {
                    return Visibility.Visible;
                } else {
                    return Visibility.Collapsed;
                }
            }
        }
    }

    public enum CiscoInOutType { In = 0, Out }

    public class CiscoStatus {
        public string wGuid { get; set; }
        public string wAgentCodeIn { get; set; }
        public string wStatusCode { get; set; }
        public CiscoInOutType wInOutType { get; set; }
    }
}