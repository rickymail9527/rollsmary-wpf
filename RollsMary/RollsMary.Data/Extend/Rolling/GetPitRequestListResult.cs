using RollsMary.Share.Resources;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.Rolling_SUNERPContext {
    public partial class GetPitRequestListResult {

        private bool _wIsSelected;
        [DataMember]
        public bool wIsSelected {
            get {

                return _wIsSelected;
            }
            set {
                _wIsSelected = value;
            }
        }

        private bool _IsShowRequestDtl;
        [DataMember]
        public bool IsShowRequestDtl {
            get {

                return _IsShowRequestDtl;
            }
            set {
                _IsShowRequestDtl = value;
            }
        }

        private char? _IsPriority = 'N';
        [DataMember]
        public char? IsPriority {
            get {
                if (TickType == "B") {
                    _IsPriority = 'Y';
                } else {
                    _IsPriority = 'N';
                }
                return _IsPriority;
            }
            set {
                _IsPriority = value;
            }
        }

        private char? _IsCashSecretPlay = 'N';
        [DataMember]
        public char? IsCashSecretPlay {
            get {
                if (LabelCashSecretPlay == 'Y') {
                    _IsCashSecretPlay = 'Y';
                } else {
                    _IsCashSecretPlay = 'N';
                }
                return _IsCashSecretPlay;
            }
            set {
                _IsCashSecretPlay = value;
            }
        }

        private char? _IsCreditSecretPlay = 'N';
        [DataMember]
        public char? IsCreditSecretPlay {
            get {
                if (LabelCreditSecretPlay == 'Y') {
                    _IsCreditSecretPlay = 'Y';
                } else {
                    _IsCreditSecretPlay = 'N';
                }
                return _IsCreditSecretPlay;
            }
            set {
                _IsCreditSecretPlay = value;
            }
        }

        private char? _IsSecretPlay = 'N';
        [DataMember]
        public char? IsSecretPlay {
            get {
                if (LabelCashSecretPlay == 'Y' || LabelCreditSecretPlay == 'Y') {
                    _IsSecretPlay = 'Y';
                } else {
                    _IsSecretPlay = 'N';
                }
                return _IsSecretPlay;
            }
            set {
                _IsSecretPlay = value;
            }
        }

        private char? _IsARolling = 'N';
        [DataMember]
        public char? IsARolling {
            get {
                if (ShowType == "A") {
                    _IsARolling = 'Y';
                }
                return _IsARolling;
            }
            set {
                _IsARolling = value;
            }
        }

        private char? _IsBRolling = 'N';
        [DataMember]
        public char? IsBRolling {
            get {
                if (ShowType == "B") {

                }
                return _IsBRolling;
            }
            set {
                _IsBRolling = value;
            }
        }


        private string _StatusStr = Lang.global_txtInProgress;
        [DataMember]
        public string StatusStr {
            get {
                if (RecStatus == 'I') {
                    _StatusStr = Lang.txtFollowAction;
                } else {
                    _StatusStr = Lang.global_txtInProgress;
                }
                return _StatusStr;
            }
            set {
                _StatusStr = value;
            }
        }

        private bool _IsAccessAgentSummary = false;
        [DataMember]
        public bool IsAccessAgentSummary {
            get {
                _IsAccessAgentSummary = false;
                return _IsAccessAgentSummary;
            }
            set {
                _IsAccessAgentSummary = value;
            }
        }


        private bool _CanConfirmIVR = true;
        [DataMember]
        public bool CanConfirmIVR {
            get {
                _CanConfirmIVR = true;
                return _CanConfirmIVR;
            }
            set {
                _CanConfirmIVR = value;
            }
        }

        private string _ATARefNoWithCardCode = "";
        [DataMember]
        public string ATARefNoWithCardCode {
            get {
                if (!string.IsNullOrEmpty(ATARefNo)) {
                    _ATARefNoWithCardCode = ATARefNo;
                } else {
                    _ATARefNoWithCardCode = "";
                }
                return _ATARefNoWithCardCode;
            }
            set {
                _ATARefNoWithCardCode = value;
            }
        }

        private string _OperateRemark = "";
        [DataMember]
        public string OperateRemark {
            get {
                _OperateRemark = Lang.global_txtChipTranTypeI + ": " + ReferNo + "\n"
                                 + Lang.global_txtRemark + ": " + RequestRemark;
                return _OperateRemark;
            }
            set {
                _OperateRemark = value;
            }
        }

        private string _RollingCard = "";
        [DataMember]
        public string RollingCard {
            get {
                if (!string.IsNullOrEmpty(CardCode)) {
                    _RollingCard = AgentCodeInDisplay + CardCode;
                }
                return _RollingCard;
            }
            set {
                _RollingCard = value;
            }
        }

        private char _IsShowType_A_With_AddCapital = 'N';
        [DataMember]
        public char IsShowType_A_With_AddCapital {
            get {
                if (ShowType == "A" && TranType == "ADDCAPITAL") {
                    _IsShowType_A_With_AddCapital = 'Y';
                }
                return _IsShowType_A_With_AddCapital;
            }
            set {
                _IsShowType_A_With_AddCapital = value;
            }
        }

        private char _IsShowType_B_With_AddCapital = 'N';
        [DataMember]
        public char IsShowType_B_With_AddCapital {
            get {
                if (ShowType == "B" && TranType == "ADDCAPITAL") {
                    _IsShowType_B_With_AddCapital = 'Y';
                }
                return _IsShowType_B_With_AddCapital;
            }
            set {
                _IsShowType_B_With_AddCapital = value;
            }
        }
    }
}
