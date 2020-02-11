using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext {

    public partial class GetPokerTranAgentLstResult {

        private bool __ShowMarketLevelType = false;
        private int __DaysCreated = 999;
        private bool __ShowHighly_Valued = false;





        [DataMember]
        public int DaysCreated {
            get {
                if (CreateDate == null)
                    return 999;
                return DateTime.UtcNow.AddHours(8).Subtract(CreateDate.Value).Days;
            }
            set { __DaysCreated = value; }
        }

        [DataMember]
        public bool ShowMarketLevelType {
            get {

                if ((MarketLevelType ?? "EMPTY") != "EMPTY")
                    __ShowMarketLevelType = true;
                return __ShowMarketLevelType;
            }
            set { __ShowMarketLevelType = value; }
        }

        [DataMember]
        public bool ShowHighly_Valued {
            get {

                if (IsHighly_Valued == "Y")
                    __ShowHighly_Valued = true;
                else
                    __ShowHighly_Valued = false;

                return __ShowHighly_Valued;
            }
            set { __ShowHighly_Valued = value; }
        }

        [DataMember]
        public string OnSiteContactByColor {
            get {
                string _rtn = "Red";
                if (MDOnSiteContactBy != null) {
                    if (MDOnSiteContactBy != 0) {
                        _rtn = "Green";
                    }
                }
                return _rtn;
            }
            set { }
        }


        [DataMember]
        public string FollowByColor {
            get {
                string _rtn = "Red";
                if (MDFollowBy != null) {
                    if (MDFollowBy != 0) {
                        _rtn = "Green";
                    }
                }
                return _rtn;
            }
            set { }
        }

        [DataMember]
        public bool HasPokerTranAgentRollRecord {
            get {
                bool _rtn = false;
                if (!string.IsNullOrEmpty(PokerTranAgentRollStatus.ToString())) {
                    _rtn = true;
                }
                return _rtn;
            }
            set { }
        }

        [DataMember]
        public bool IsRollingCardActive {
            get {
                bool _rtn = false;
                if (RecStage == "ACTIVE") {
                    _rtn = true;
                }
                return _rtn;
            }
            set { }
        }


        [DataMember]
        public bool HasCapitalAmt {
            get {
                bool _rtn = false;
                if (CapitalAmt > 0) {
                    _rtn = true;
                }
                return _rtn;
            }
            set { }
        }


        [DataMember]
        public bool IsEnableSendSMS {
            get {
                bool _rtn = false;
                if (PokerTranAgentRollStatus == 'T' && RecStage == "TERM" && HasSendSMS == 'N') {
                    _rtn = true;
                }
                return _rtn;
            }
            set { }
        }


        [DataMember]
        public string wRowColor {
            get {
                string _rtn = "";
                if (PokerTranAgentRollStatus == 'T' && RecStage == "TERM") {
                    _rtn = "#B7B7B7";
                } else if (string.IsNullOrEmpty(PokerTranAgentRollStatus.ToString()) && RecStage == "ACTIVE") {
                    _rtn = "#FFEBEB";
                } else {
                    _rtn = "#F9F9F9";
                }
                return _rtn;
            }
            set { }
        }
    }
}
