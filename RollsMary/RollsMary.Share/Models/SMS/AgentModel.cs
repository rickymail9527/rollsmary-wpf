namespace RollsMary.Share.Models.SMS {

    public class AgentModel {
        public long RowID { get; set; }

        public int wCompNo { get; set; }

        public string wCageCodeIn { get; set; }

        public string wAgentCode { get; set; }

        public string wSubCode { get; set; }

        public string wAgentCodeIn { get; set; }

        private string __wCName;

        public string wCName {
            get {
                return Utils.GetSMSMaskClientName(__wCName);
            }
            set {
                __wCName = value;
            }
        }

        private string __wEName;

        public string wEName {
            get {
                return Utils.GetSMSMaskClientName(__wEName);
            }
            set {
                __wEName = value;
            }
        }

        private string __wNickName;
        public string wNickName {
            get {
                return Utils.GetSMSMaskClientName(__wNickName);
            }
            set {
                __wNickName = value;
            }
        }

        public char wSex { get; set; }

        public System.Nullable<System.DateTime> wBirthDate { get; set; }

        public string wAddress { get; set; }

        public string wTel { get; set; }

        public string wTelSMS { get; set; }

        public string wTelSMS_Roll { get; set; }

        public string wIDType { get; set; }

        public string wIDNo { get; set; }

        public string wNationality { get; set; }

        public string wProvince { get; set; }

        public string wLang1 { get; set; }

        public string wLang2 { get; set; }

        public string wEmail { get; set; }

        public string wRemark { get; set; }

        public string wGroupRemark { get; set; }

        public string wWebPassword { get; set; }

        public int wAgentLevel { get; set; }

        public string wUpLvlAgentCodeIn { get; set; }

        public string wIntroducerCodeIn { get; set; }

        public string wIntroducerCodeIn2 { get; set; }

        public string wIntroducerRemark { get; set; }

        public string wAllLevelAgentCodeIn { get; set; }

        public string wMemberCardNo { get; set; }

        public System.Nullable<char> wAuComm { get; set; }

        public System.Nullable<char> wAuStore { get; set; }

        public System.Nullable<char> wAuIOU { get; set; }

        public System.Nullable<char> wAuRoom { get; set; }

        public System.Nullable<char> wAuTicket { get; set; }

        public System.Nullable<char> wAuExp { get; set; }

        public System.Nullable<char> wAuStoreBook { get; set; }

        public System.Nullable<char> wAuOther { get; set; }

        public string wAuOtherRemark { get; set; }

        public string wRelateAgentCodeIn { get; set; }

        public string wAccountType { get; set; }

        public string wAccountType1 { get; set; }

        public System.DateTime wCreateDate { get; set; }

        public System.Nullable<System.DateTime> wTerminateDate { get; set; }

        public string wLineGrp { get; set; }

        public char wStatus { get; set; }

        public string wCurAgentCodeIn { get; set; }

        public string wCurAgentCode { get; set; }

        public string wType { get; set; }

        public System.Nullable<long> wUpdBy { get; set; }

        public System.Nullable<System.DateTime> wUpdDt { get; set; }

        public string wTelSMS_IOU { get; set; }

        public char wStoreLock { get; set; }

        public char wStoreNegative { get; set; }

        public string wSort1 { get; set; }

        public string wSort2 { get; set; }

        public string wSort3 { get; set; }

        public System.Nullable<System.DateTime> wShareJoinDate { get; set; }

        public System.Nullable<char> wIsShareGrp { get; set; }

        public System.Nullable<int> wShareLevel { get; set; }

        public System.Nullable<decimal> wStoreAmt { get; set; }

        public string wStoreNoInt { get; set; }

        public string wTelSMS_Exp { get; set; }

        public System.Nullable<char> wSmsSingleRoom { get; set; }

        public string wTelOther { get; set; }

        public string wIntroducerStaff { get; set; }

        public string wAuthIdentity { get; set; }

        public string wCity { get; set; }

        public System.Nullable<long> wAuthBy { get; set; }

        public string wInternalRemark { get; set; }

        public string wGroupNo { get; set; }

        public string wAgentNo { get; set; }

        public string wAgentCode_Src { get; set; }

        public string wAgentCode_Old { get; set; }

        public string wShareGrp { get; set; }

        public string wAgentCode_Display { get; set; }

        public System.Nullable<char> wInternalUse { get; set; }

        public string wAcctType { get; set; }

        public string wAppliedBy { get; set; }

        public string wTitle { get; set; }

        public string wTitleOther { get; set; }

        private string __wLastName;

        public string wLastName {
            get {
                return Utils.GetSMSMaskClientName(__wLastName);
            }
            set {
                __wLastName = value;
            }
        }


        private string __wFirstName;
        public string wFirstName {
            get {
                return "*";
            }
            set {
                __wFirstName = value;
            }
        }

        public string wPinyin { get; set; }

        public string wPhoneOthers { get; set; }

        public string wPhoneSameAsSms { get; set; }

        public string wSmsTested { get; set; }

        public string wWeibo { get; set; }

        public string wQQ { get; set; }

        public string wFacebook { get; set; }

        public string wOtherSocialMedia { get; set; }

        public string wPostalCode { get; set; }

        public string wStaffReferral { get; set; }

        public string wSpokenLang { get; set; }

        public string _wSpokenOther { get; set; }

        public string wWrittenLang { get; set; }

        public string wContactMethod { get; set; }

        public System.Nullable<bool> wHasNameCard { get; set; }

        public System.Nullable<System.DateTime> wDtCrt { get; set; }

        public System.Nullable<System.DateTime> wDtApproved { get; set; }

        public string wCountry { get; set; }

        public System.Nullable<int> wTempAppId { get; set; }

        public System.Nullable<System.DateTime> wPassptExpiry { get; set; }

        public System.Nullable<long> wApprovedby { get; set; }

        public System.Nullable<long> wCrtby { get; set; }

        public System.Nullable<char> wCanBeElite { get; set; }

        public System.Nullable<char> wIsInterestedInGoft { get; set; }

        public System.Nullable<char> wIsBindingMobileSunApps { get; set; }

        public System.Nullable<char> wIsNameCardProvided { get; set; }

        public System.Nullable<char> wOverseasVIPExp { get; set; }

        public string wOverseasVIPExpDtl { get; set; }

        public string wAgentType { get; set; }

        public string wLevelType { get; set; }

        public System.Nullable<decimal> wHoldStoreCashChip { get; set; }

        public string wOperateAppsPwd { get; set; }

        public System.Nullable<short> wFailCnt { get; set; }

        public string wOperateAppsDeviceID { get; set; }

        public string wTelSMS_OpIntroducer { get; set; }

        public System.Nullable<decimal> wStoreNegativeAmt { get; set; }

        public string wIVRPwd { get; set; }

        public string wOccupation { get; set; }

        public string wAssetsReport { get; set; }

        public string wOverseasTimes { get; set; }

        public string wOverseasArea { get; set; }

        public string wOverseasFrequency { get; set; }

        public string wOtherCageCredit { get; set; }

        public string wOtherCage { get; set; }

        public string wOtherCageType { get; set; }

        public string wPost { get; set; }

        public System.Nullable<char> wAuShopping { get; set; }

        public string wTelSMS_Foreign { get; set; }

        public string wCounty { get; set; }

        public string wIOUContractNo { get; set; }

        public string wCashIOUContractNo { get; set; }

        public string wRelation { get; set; }

        public string wRelativeName { get; set; }

        public string wRelativeDepartment { get; set; }

        public string wAgentCreateAmt { get; set; }

        public string wOperateBidPwd { get; set; }

        public string wPercentAgent { get; set; }

        public string wPercentPlayer { get; set; }

        public System.Nullable<char> wIsDirectCreditAcc { get; set; }

        public string wNoIVR { get; set; }

        public System.Nullable<long> wImportRid { get; set; }

        public string wFormNumber { get; set; }

        public string wViewGrp { get; set; }

        public string wWeChat { get; set; }

        public System.Nullable<System.DateTime> wIDExpireDate { get; set; }

        public System.Nullable<char> wExpTerminate { get; set; }

        public System.Nullable<char> wExpAutoTransfer { get; set; }

        public string wSMS_Remark { get; set; }

        public string wWhatsapp { get; set; }

        public string wLine { get; set; }

        public System.Nullable<System.DateTime> wExpireDatetime { get; set; }

        public string wEliteMember { get; set; }

        public string wOthersIDType { get; set; }

        public string wUseCode { get; set; }

        public string wAgentLoginID {
            get {
                return string.IsNullOrEmpty(wAgentCode_Old) ? wAgentCode : wAgentCode_Old;
            }
            set { wAgentLoginID = value; }
        }

        private string __wAgentLoginPW = "";
        public string wAgentLoginPW {
            get { return __wAgentLoginPW; }
            set { __wAgentLoginPW = value; }
        }
    }
}