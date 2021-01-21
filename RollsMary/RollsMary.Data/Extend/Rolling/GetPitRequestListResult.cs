using System.Runtime.Serialization;
using RollsMary.Share.Resources;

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
                } else if (!string.IsNullOrEmpty(BTARefNo)) {
                    _ATARefNoWithCardCode = BTARefNo;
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

        private char _IsExistedRefNo = 'N';
        [DataMember]
        public char IsExistedRefNo {
            get {
                if (!string.IsNullOrEmpty(ATARefNo) || !string.IsNullOrEmpty(BTARefNo)) {
                    _IsExistedRefNo = 'Y';
                }
                return _IsExistedRefNo;
            }
            set {
                _IsExistedRefNo = value;
            }
        }

        private char _FollowUpTogether = 'N';
        [DataMember]
        public char FollowUpTogether {
            get {
                _FollowUpTogether = 'N';
                return _FollowUpTogether;
            }
            set {
                _FollowUpTogether = value;
            }
        }

        private char _IsEnableFollowUpTogether = 'Y';
        [DataMember]
        public char IsEnableFollowUpTogether {
            get {
                _IsEnableFollowUpTogether = 'Y';
                return _IsEnableFollowUpTogether;
            }
            set {
                _IsEnableFollowUpTogether = value;
            }
        }

        private char _IsBPlayCompany = 'Y';
        [DataMember]
        public char IsBPlayCompany {
            get {
                _IsBPlayCompany = 'Y';
                return _IsBPlayCompany;
            }
            set {
                _IsBPlayCompany = value;
            }
        }


        private string _RecordState = "";
        [DataMember]
        public string RecordState {
            get {
                return _RecordState;
            }
            set {
                _RecordState = value;
            }
        }

    }
}
