using System;

namespace RollsMary.Web.Models {
    /// <summary>
    /// Rollex To Rollex Api Class - 1.Agent (mAgent)
    /// </summary>
    public partial class ApiAgent :ApiBaseAgent{
        public string wSubCode { get; set; }

        public string wCName { get; set; }
        public string wEName { get; set; }
        public string wNickName { get; set; }
        public string wSex { get; set; }
        //--10
        public DateTime? wBirthDate { get; set; }
        public string wAddress { get; set; }
        public string wTel { get; set; }
        public string wTelSMS { get; set; }
        public string wTelSMS_Roll { get; set; }

        public string wIDType { get; set; }
        public string wIDNo { get; set; }
        public string wNationality { get; set; }
        public string wProvince { get; set; }
        public string wLang1 { get; set; }
        //--20
        public string wLang2 { get; set; }
        public string wEmail { get; set; }
        public string wRemark { get; set; }
        public string wGroupRemark { get; set; }
        public string wWebPassword { get; set; }

        public string wAgentLevel { get; set; }
        public string wUpLvlAgentCodeIn { get; set; }
        public string wIntroducerCodeIn { get; set; }
        public string wIntroducerCodeIn2 { get; set; }
        public string wIntroducerRemark { get; set; }
        //--30
        public string wAllLevelAgentCodeIn { get; set; }
        public string wMemberCardNo { get; set; }
        public string wAuComm { get; set; }
        public string wAuStore { get; set; }
        public string wAuIOU { get; set; }

        public string wAuRoom { get; set; }
        public string wAuTicket { get; set; }
        public string wAuExp { get; set; }
        public string wAuStoreBook { get; set; }
        public string wAuOther { get; set; }
        //--40
        public string wAuOtherRemark { get; set; }
        public string wRelateAgentCodeIn { get; set; }
        public string wAccountType { get; set; }
        public string wAccountType1 { get; set; }
        public DateTime wCreateDate { get; set; }

        public DateTime? wTerminateDate { get; set; }
        public string wLineGrp { get; set; }
        public string wStatus { get; set; }
        public string wCurAgentCodeIn { get; set; }
        public string wCurAgentCode { get; set; }
        //--50
        public string wType { get; set; }
        public long? wUpdBy { get; set; }
        public DateTime? wUpdDt { get; set; }
        public string wTelSMS_IOU { get; set; }
        public string wStoreLock { get; set; }

        public string wStoreNegative { get; set; }
        public string wSort1 { get; set; }
        public string wSort2 { get; set; }
        public string wSort3 { get; set; }
        public DateTime? wShareJoinDate { get; set; }
        //--60
        public string wIsShareGrp { get; set; }
        public int? wShareLevel { get; set; }
        public decimal? wStoreAmt { get; set; }
        public string wStoreNoInt { get; set; }
        public string wTelSMS_Exp { get; set; }

        public string wSmsSingleRoom { get; set; }
        public string wTelOther { get; set; }
        public string wIntroducerStaff { get; set; }
        public string wAuthIdentity { get; set; }
        public string wCity { get; set; }
        //--70
        public long? wAuthBy { get; set; }
        public string wInternalRemark { get; set; }
        public string wGroupNo { get; set; }
        public string wAgentNo { get; set; }
        public string wAgentCode_Src { get; set; }

        public string wAgentCode_Old { get; set; }
        public string wShareGrp { get; set; }
        public string wAgentCode_Display { get; set; }
        public string wInternalUse { get; set; }
        public string wAcctType { get; set; }
        //--80
        public string wAppliedBy { get; set; }
        public string wTitle { get; set; }
        public string wTitleOther { get; set; }
        public string wLastName { get; set; }
        public string wFirstName { get; set; }

        public string wPinyin { get; set; }
        public string wPhoneOthers { get; set; }
        public string wPhoneSameAsSms { get; set; }
        public string wSmsTested { get; set; }
        public string wWeibo { get; set; }
        //--90
        public string wQQ { get; set; }
        public string wFacebook { get; set; }
        public string wOtherSocialMedia { get; set; }
        public string wPostalCode { get; set; }
        public string wStaffReferral { get; set; }

        public string wSpokenLang { get; set; }
        public string wSpokenOther { get; set; }
        public string wWrittenLang { get; set; }
        public string wContactMethod { get; set; }
        public bool? wHasNameCard { get; set; }
        //--100
        public DateTime? wDtCrt { get; set; }
        public DateTime? wDtApproved { get; set; }
        public string wCountry { get; set; }
        public int? wTempAppId { get; set; }
        public DateTime? wPassptExpiry { get; set; }

        public long? wApprovedby { get; set; }
        public long? wCrtby { get; set; }
        public string wCanBeElite { get; set; }
        public string wIsInterestedInGoft { get; set; }
        public string wIsBindingMobileSunApps { get; set; }
        //--110
        public string wIsNameCardProvided { get; set; }
        public string wOverseasVIPExp { get; set; }
        public string wOverseasVIPExpDtl { get; set; }
        public string wAgentType { get; set; }
        public string wLevelType { get; set; }

        public decimal? wHoldStoreCashChip { get; set; }
        public string wOperateAppsPwd { get; set; }
        public short? wFailCnt { get; set; }
        public string wOperateAppsDeviceID { get; set; }
        public string wTelSMS_OpIntroducer { get; set; }
        //--120
        public decimal? wStoreNegativeAmt { get; set; }
        public string wIVRPwd { get; set; }
        public string wOccupation { get; set; }
        public string wAssetsReport { get; set; }
        public string wOverseasTimes { get; set; }

        public string wOverseasArea { get; set; }
        public string wOverseasFrequency { get; set; }
        public string wOtherCageCredit { get; set; }
        public string wOtherCage { get; set; }
        public string wOtherCageType { get; set; }
        //--130
        public string wPost { get; set; }
        public string wAuShopping { get; set; }
        public string wTelSMS_Foreign { get; set; }
        public string wCounty { get; set; }
        public string wIOUContractNo { get; set; }

        public string wCashIOUContractNo { get; set; }
        public string wRelation { get; set; }
        public string wRelativeName { get; set; }
        public string wRelativeDepartment { get; set; }
        public string wAgentCreateAmt { get; set; }
        //--140
        public string wOperateBidPwd { get; set; }
        public string wPercentAgent { get; set; }
        public string wPercentPlayer { get; set; }
        public string wIsDirectCreditAcc { get; set; }
        public string wNoIVR { get; set; }

    }

    /// <summary>
    /// Rollex To Rollex Api Class - Agent (mAgentPhoto)
    /// </summary>

    public partial class ApiAgent {


        public string SyncType { get; set; } 
        public string wPhoto { get; set; }
        public string wIDCopy { get; set; }
        public string wPassport { get; set; }
        public string wAppForm { get; set; }
        public string wSignature { get; set; }
        public DateTime? wPhotoDt { get; set; }
        public DateTime? wIDCopyDt { get; set; }
        public DateTime? wPassportDt { get; set; }
        public DateTime? wAppFormDt { get; set; }
        public DateTime? wSignatureDt { get; set; }

    }

    public partial class ApiAgent {
        public string wCaliAgentCodeIn { get;set; }
        public string wSuncityAgentCodeIn{get;set;}
        public string wOrigAgentCodeIn { get; set; }
        public string wOrigAgentCode { get; set; }
        public string wOrigLineGrp { get; set; }
        public string wOrigUpLvlAgentCodeIn { get; set; }
        private bool _isCaliMapping = false;
        public bool IsCaliMapping {
            get { return _isCaliMapping; }
            set { _isCaliMapping = value; }
        }
        public string wAgentCodeMappingSuncityCodeInList { get; set; }
    }
}
