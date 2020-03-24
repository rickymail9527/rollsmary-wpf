using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class AgentDtlFieldNameOptLst {
        private static List<Option> __lst = new List<Option>();

        static AgentDtlFieldNameOptLst() {
            //基本資料
            __lst.Add(new Option() { Key = "wSmallAmount", Title = Lang.wSmallAmount, wDescr = Lang.txtBasicInfo });
            __lst.Add(new Option() { Key = "wIOUContractNo", Title = Lang.txtIOUContractNo, wDescr = Lang.txtBasicInfo });
            __lst.Add(new Option() { Key = "wCreateDate", Title = Lang.wCreateDate, wDescr = Lang.txtBasicInfo });
            __lst.Add(new Option() { Key = "wShareJoinDate", Title = Lang.wCreateDate, wDescr = Lang.txtBasicInfo });
            __lst.Add(new Option() { Key = "wCName", Title = Lang.wCName, wDescr = Lang.txtBasicInfo });
            __lst.Add(new Option() { Key = "wEName", Title = Lang.wEName, wDescr = Lang.txtBasicInfo });
            __lst.Add(new Option() { Key = "wNickName", Title = Lang.wNickName, wDescr = Lang.txtBasicInfo });
            __lst.Add(new Option() { Key = "wPinyin", Title = Lang.wPinyin, wDescr = Lang.txtBasicInfo });
            __lst.Add(new Option() { Key = "wSex", Title = Lang.wSex, wDescr = Lang.txtBasicInfo });
            __lst.Add(new Option() { Key = "wBirthDate", Title = Lang.wBirthDate, wDescr = Lang.txtBasicInfo });
            __lst.Add(new Option() { Key = "wAgentType", Title = Lang.wAgentType, wDescr = Lang.txtBasicInfo });
            __lst.Add(new Option() { Key = "wIsManualAgentType", Title = Lang.wIsManualAgentType, wDescr = Lang.txtBasicInfo });
            __lst.Add(new Option() { Key = "wLevelType", Title = Lang.wLevelType, wDescr = Lang.txtBasicInfo });
            __lst.Add(new Option() { Key = "wAgentTypeRemark", Title = Lang.txtAgentTypeRemark, wDescr = Lang.txtBasicInfo });
            __lst.Add(new Option() { Key = "wAcctType", Title = Lang.txtAcctType, wDescr = Lang.txtBasicInfo });
            __lst.Add(new Option() { Key = "wAppliedBy", Title = Lang.txtAppliedBy, wDescr = Lang.txtBasicInfo });
            __lst.Add(new Option() { Key = "wLang1", Title = Lang.wLang1, wDescr = Lang.txtBasicInfo });
            __lst.Add(new Option() { Key = "wAccountType", Title = Lang.wAccountType, wDescr = Lang.txtBasicInfo });
            __lst.Add(new Option() { Key = "wWrittenLang", Title = Lang.wWrittenLang, wDescr = Lang.txtBasicInfo });
            __lst.Add(new Option() { Key = "wContactMethod", Title = Lang.wContactMethod, wDescr = Lang.txtBasicInfo });
            __lst.Add(new Option() { Key = "wStatus", Title = Lang.wStatus, wDescr = Lang.txtBasicInfo });
            __lst.Add(new Option() { Key = "wTerminateDate", Title = Lang.wTerminateDate, wDescr = Lang.txtBasicInfo });

            //聯絡資料
            __lst.Add(new Option() { Key = "wTel", Title = Lang.wTel, wDescr = Lang.txtAgentContactDetail });
            __lst.Add(new Option() { Key = "wTelOther", Title = Lang.wTelOther, wDescr = Lang.txtAgentContactDetail });
            __lst.Add(new Option() { Key = "wProvinceDesc", Title = Lang.wBirthNationality, wDescr = Lang.txtAgentContactDetail });
            __lst.Add(new Option() { Key = "wPlaceOfIssueDesc", Title = Lang.txtPlaceOfIssue, wDescr = Lang.txtAgentContactDetail });
            // __lst.Add(new Option() { Key = "wCounty", Title = Lang.wCounty, wDescr = Lang.txtAgentContactDetail });
            // __lst.Add(new Option() { Key = "wCity", Title = Lang.wCity, wDescr = Lang.txtAgentContactDetail });
            __lst.Add(new Option() { Key = "wAddress", Title = Lang.wAddress, wDescr = Lang.txtAgentContactDetail });
            // __lst.Add(new Option() { Key = "wNationality", Title = Lang.global_txtStateCountry_Label, wDescr = Lang.txtAgentContactDetail });
            __lst.Add(new Option() { Key = "wNationalityDesc", Title = Lang.global_txtStateCountry_Label, wDescr = Lang.txtAgentContactDetail });
            __lst.Add(new Option() { Key = "wCountyDesc", Title = Lang.wCounty, wDescr = Lang.txtAgentContactDetail });
            __lst.Add(new Option() { Key = "wCityDesc", Title = Lang.wCity, wDescr = Lang.txtAgentContactDetail });
            __lst.Add(new Option() { Key = "wProvinceDesc", Title = Lang.wProvince, wDescr = Lang.txtAgentContactDetail });

            //其他
            __lst.Add(new Option() { Key = "wIntroducerStaff", Title = Lang.wIntroducerStaff, wDescr = Lang.txtOther });
            __lst.Add(new Option() { Key = "wFollowByUsrID", Title = Lang.txtStaffFollowLst, wDescr = Lang.txtOther });
            __lst.Add(new Option() { Key = "wIDType", Title = Lang.wIDType, wDescr = Lang.txtOther });
            __lst.Add(new Option() { Key = "wIDNo", Title = Lang.wIDNo, wDescr = Lang.txtOther });
            __lst.Add(new Option() { Key = "wCounty", Title = Lang.wCounty, wDescr = Lang.txtOther });
            __lst.Add(new Option() { Key = "wPassptExpiry", Title = Lang.global_txtIDExpireDate, wDescr = Lang.txtOther });
            __lst.Add(new Option() { Key = "wEmail", Title = Lang.wEmail, wDescr = Lang.txtOther });
            __lst.Add(new Option() { Key = "wSMS_Remark", Title = Lang.wSMS_Remark, wDescr = Lang.txtOther });
            __lst.Add(new Option() { Key = "wQQ", Title = Lang.wQQ, wDescr = Lang.txtOther });
            __lst.Add(new Option() { Key = "wWeChat", Title = Lang.wWeChat, wDescr = Lang.txtOther });
            __lst.Add(new Option() { Key = "wWhatsapp", Title = Lang.wWhatsapp, wDescr = Lang.txtOther });
            __lst.Add(new Option() { Key = "wLine", Title = Lang.wLine, wDescr = Lang.txtOther });
            __lst.Add(new Option() { Key = "wOtherSocialMedia", Title = Lang.wOtherSocialMedia, wDescr = Lang.txtOther });
            __lst.Add(new Option() { Key = "wOccupation", Title = Lang.wOccupation, wDescr = Lang.txtOther });

            __lst.Add(new Option() { Key = "wPost", Title = Lang.wPost, wDescr = Lang.txtOther });
            __lst.Add(new Option() { Key = "wAssetsReport", Title = Lang.wAssetsReport, wDescr = Lang.txtOther });
            __lst.Add(new Option() { Key = "wAgentCreateAmt", Title = Lang.wAgentCreateAmt, wDescr = Lang.txtOther });
            __lst.Add(new Option() { Key = "wIsBindingMobileSunApps", Title = Lang.txtIsBindingMobileSunApps, wDescr = Lang.txtOther });
            __lst.Add(new Option() { Key = "wIsNameCardProvided", Title = Lang.txtIsNameCardProvided, wDescr = Lang.txtOther });
            __lst.Add(new Option() { Key = "wExpTerminate", Title = Lang.wStopExt, wDescr = Lang.txtOther });
            __lst.Add(new Option() { Key = "wOverseasVIPExp", Title = Lang.txtOverseasVIPExp, wDescr = Lang.txtOther });
            __lst.Add(new Option() { Key = "wOverseasVIPExpDtl", Title = Lang.txtOverseasVIPExp, wDescr = Lang.txtOther });

            __lst.Add(new Option() { Key = "wOverseasTimes", Title = Lang.txtNumberOfTimes, wDescr = Lang.txtOther });
            __lst.Add(new Option() { Key = "wOverseasFrequency", Title = Lang.txtFrequency, wDescr = Lang.txtOther });
            __lst.Add(new Option() { Key = "wOtherCageCredit", Title = Lang.txtOtherCageCredit, wDescr = Lang.txtOther });
            __lst.Add(new Option() { Key = "wOtherCage", Title = Lang.txtOtherCage, wDescr = Lang.txtOther });
            __lst.Add(new Option() { Key = "wOtherCageType", Title = Lang.txtOtherCageType, wDescr = Lang.txtOther });
            __lst.Add(new Option() { Key = "wRelation", Title = Lang.txtRelativesEmployedBySuncityGroup, wDescr = Lang.txtOther });
            __lst.Add(new Option() { Key = "wTelebetCurrCode", Title = Lang.txtAgentTelbCurrency, wDescr = Lang.txtOther });
            __lst.Add(new Option() { Key = "wTelbCashType", Title = Lang.txtCashType, wDescr = Lang.txtOther });
            __lst.Add(new Option() { Key = "wOtherCageType", Title = Lang.txtOtherCageType, wDescr = Lang.txtOther });
            __lst.Add(new Option() { Key = "wTelebetCurrCode", Title = Lang.txtAgentTelbCurrency, wDescr = Lang.txtOther });
            __lst.Add(new Option() { Key = "wTelbCashType", Title = Lang.txtCashType, wDescr = Lang.txtOther });
            __lst.Add(new Option() { Key = "wRelateAgentCodeIn", Title = Lang.wRelatedAgentCodeIn, wDescr = Lang.txtOther });
            __lst.Add(new Option() { Key = "wIntroducerCodeIn", Title = Lang.wIntroducerCodeIn1, wDescr = Lang.txtOther });
            __lst.Add(new Option() { Key = "wIntroducerCodeIn2", Title = Lang.wIntroducerCodeIn2, wDescr = Lang.txtOther });
            __lst.Add(new Option() { Key = "wOverseasArea", Title = Lang.txtArea, wDescr = Lang.txtOther });
            __lst.Add(new Option() { Key = "wRelation", Title = Lang.txtRelation, wDescr = Lang.txtOther });
            __lst.Add(new Option() { Key = "wRelativeName", Title = Lang.global_txtName, wDescr = Lang.txtOther });
            __lst.Add(new Option() { Key = "wRelativeDepartment", Title = Lang.txtDept, wDescr = Lang.txtOther });



            //授權人
            __lst.Add(new Option() { Key = "wAuthIdentity", Title = Lang.wAuthIdentity, wDescr = Lang.AuthIdentityAUTH });
            __lst.Add(new Option() { Key = "wAu_Comm", Title = Lang.wAuComm, wDescr = Lang.AuthIdentityAUTH });
            __lst.Add(new Option() { Key = "wAu_Store", Title = Lang.wAuStore, wDescr = Lang.AuthIdentityAUTH });
            __lst.Add(new Option() { Key = "wAu_IOU", Title = Lang.wAuIOU, wDescr = Lang.AuthIdentityAUTH });
            __lst.Add(new Option() { Key = "wAuOther", Title = Lang.wAuOther, wDescr = Lang.AuthIdentityAUTH });
            __lst.Add(new Option() { Key = "wAuOtherRemark", Title = Lang.wAuOther, wDescr = Lang.AuthIdentityAUTH });
            __lst.Add(new Option() { Key = "wAu_ALL_Exp_Auth", Title = Lang.typeCRM_ALLBOOKING_Core, wDescr = Lang.AuthIdentityAUTH });

            __lst.Add(new Option() { Key = "wAu_Room", Title = Lang.txtRoomNo, wDescr = Lang.AuthIdentityAUTH });
            __lst.Add(new Option() { Key = "wAu_Free_Car", Title = Lang.txtAu_Free_Car, wDescr = Lang.AuthIdentityAUTH });
            __lst.Add(new Option() { Key = "wAu_Charged_Car", Title = Lang.txtAu_Charged_Car, wDescr = Lang.AuthIdentityAUTH });

            __lst.Add(new Option() { Key = "wAu_Place_Expense_Cate_F", Title = Lang.txtAu_Place_Expense_Cate_F, wDescr = Lang.AuthIdentityAUTH });
            __lst.Add(new Option() { Key = "wAu_Signthe_Bill", Title = Lang.txtAu_Signthe_Bill, wDescr = Lang.AuthIdentityAUTH });
            __lst.Add(new Option() { Key = "wAu_Boat", Title = Lang.txtAu_Boat, wDescr = Lang.AuthIdentityAUTH });
            __lst.Add(new Option() { Key = "wAu_Show_Ticket", Title = Lang.ShowTic, wDescr = Lang.AuthIdentityAUTH });
            __lst.Add(new Option() { Key = "wAu_Ticket", Title = Lang.AirTic, wDescr = Lang.AuthIdentityAUTH });
            __lst.Add(new Option() { Key = "wAu_Flight", Title = Lang.wHelicopter, wDescr = Lang.AuthIdentityAUTH });

            __lst.Add(new Option() { Key = "wAu_Private_Plane_Booking", Title = Lang.typePRIVATEPLANETICKET_Core, wDescr = Lang.AuthIdentityAUTH });
            __lst.Add(new Option() { Key = "wAu_Checkin_Booking", Title = Lang.typeCHECK_IN_SERVICE_Core, wDescr = Lang.AuthIdentityAUTH });
            __lst.Add(new Option() { Key = "wAu_Visa", Title = Lang.wIDType_VISA, wDescr = Lang.AuthIdentityAUTH });
            __lst.Add(new Option() { Key = "wAu_Shopping", Title = Lang.wAuShopping, wDescr = Lang.AuthIdentityAUTH });
            __lst.Add(new Option() { Key = "wAu_Yacht", Title = Lang.txtAu_Yacht, wDescr = Lang.AuthIdentityAUTH });
            __lst.Add(new Option() { Key = "wAu_Sun_Trip", Title = Lang.txtAu_Sun_Trip, wDescr = Lang.AuthIdentityAUTH });
            __lst.Add(new Option() { Key = "wAu_Wallet", Title = Lang.txtAu_Wallet, wDescr = Lang.AuthIdentityAUTH });
            __lst.Add(new Option() { Key = "wAu_Check_Point", Title = Lang.txtAu_Check_Point, wDescr = Lang.AuthIdentityAUTH });

            __lst.Add(new Option() { Key = "wAuRemark", Title = Lang.txtRemarkTitle, wDescr = Lang.AuthIdentityAUTH });
            __lst.Add(new Option() { Key = "wAuRemarkValue", Title = Lang.txtRemarkTitle, wDescr = Lang.AuthIdentityAUTH });
            __lst.Add(new Option() { Key = "wExpireDatetime", Title = Lang.wEffectYearMth, wDescr = Lang.AuthIdentityAUTH });

            //一般設定
            __lst.Add(new Option() { Key = "wRollSMSUnderAgent", Title = Lang.txtRollingSMSUnderAgent, wDescr = Lang.txtAgentGeneralLabel });
            __lst.Add(new Option() { Key = "wLabelCashSecretPlay", Title = Lang.wLabelCashSecretPlay, wDescr = Lang.txtAgentGeneralLabel });
            __lst.Add(new Option() { Key = "wLabelCreditSecretPlay", Title = Lang.wLabelCreditSecretPlay, wDescr = Lang.txtAgentGeneralLabel });
            __lst.Add(new Option() { Key = "wLabelIsFreeMargin", Title = Lang.wLabelIsFreeMargin, wDescr = Lang.txtAgentGeneralLabel });
            __lst.Add(new Option() { Key = "wIsExtGrp", Title = Lang.wIsExtGrp, wDescr = Lang.txtAgentGeneralLabel });


            //特別設定
            __lst.Add(new Option() { Key = "wStoreLock", Title = Lang.wStoreLock, wDescr = Lang.txtAgentSpecialLabel });
            __lst.Add(new Option() { Key = "wStoreNoInt", Title = Lang.wStoreNoInt, wDescr = Lang.txtAgentSpecialLabel });
            __lst.Add(new Option() { Key = "wNoIVR", Title = Lang.wNoIVR, wDescr = Lang.txtAgentSpecialLabel });
            __lst.Add(new Option() { Key = "wStoreNegative", Title = Lang.wStoreNegative, wDescr = Lang.txtAgentSpecialLabel });
            __lst.Add(new Option() { Key = "wStoreNegativeAmt", Title = Lang.wStoreNegative, wDescr = Lang.txtAgentSpecialLabel });
            __lst.Add(new Option() { Key = "wInternalUse", Title = Lang.wIsInternalUse, wDescr = Lang.txtAgentSpecialLabel });
            __lst.Add(new Option() { Key = "wStoreOutPeriodLimit", Title = Lang.wStoreOutPeriodLimit, wDescr = Lang.txtAgentSpecialLabel });
            __lst.Add(new Option() { Key = "wStoreOutPeriodLimitAmt", Title = Lang.wStoreOutPeriodLimit, wDescr = Lang.txtAgentSpecialLabel });
            __lst.Add(new Option() { Key = "wStoreOutOneTimeLimit", Title = Lang.wStoreOutOneTimeLimit, wDescr = Lang.txtAgentSpecialLabel });
            __lst.Add(new Option() { Key = "wStoreOutOneTimeLimitAmt", Title = Lang.wStoreOutOneTimeLimit, wDescr = Lang.txtAgentSpecialLabel });
            __lst.Add(new Option() { Key = "wIsActivatePoker", Title = Lang.txtIsActivatePoker, wDescr = Lang.txtAgentSpecialLabel });
            __lst.Add(new Option() { Key = "wIsInsurePoker", Title = Lang.txtIsInsurePoker, wDescr = Lang.txtAgentSpecialLabel });
            __lst.Add(new Option() { Key = "wIsPokerMNotic", Title = Lang.txtIsPokerMNotic, wDescr = Lang.txtAgentSpecialLabel });
            __lst.Add(new Option() { Key = "wExcludePokerComm", Title = Lang.txtExcludePokerComm, wDescr = Lang.txtAgentSpecialLabel });

            //特別會員類型設定
            __lst.Add(new Option() { Key = "wIsSupremacy", Title = Lang.wIsSupremacy, wDescr = Lang.txtAgentSpecialAccountTypeLabel });

            //SMS and TEL
            __lst.Add(new Option() { Key = "TEL_GRP_TEL", Title = "IVR", wDescr = "" });
            __lst.Add(new Option() { Key = "TEL_GRP_APP", Title = Lang.txtIsBindingMobileSunApps, wDescr = "" });
            __lst.Add(new Option() { Key = "TEL_GRP_OTHERS", Title = Lang.txtOther, wDescr = "" });

            __lst.Add(new Option() { Key = "SMS_GRP_ACCOUNT", Title = Lang.type_SMS_GRP_ACCOUNT, wDescr = "" });
            __lst.Add(new Option() { Key = "SMS_GRP_COMMISSION", Title = Lang.type_SMS_GRP_COMMISSION, wDescr = "" });
            __lst.Add(new Option() { Key = "SMS_GRP_EXPENSE", Title = Lang.type_SMS_GRP_EXPENSE, wDescr = "" });
            __lst.Add(new Option() { Key = "SMS_GRP_BOOKING", Title = Lang.type_SMS_GRP_BOOKING, wDescr = "" });
            __lst.Add(new Option() { Key = "SMS_GRP_IOU", Title = Lang.type_SMS_GRP_IOU, wDescr = "" });
            __lst.Add(new Option() { Key = "SMS_GRP_OTHER", Title = Lang.type_SMS_GRP_OTHER, wDescr = "" });
            __lst.Add(new Option() { Key = "SMS_GRP_PROMO", Title = Lang.type_SMS_GRP_PROMO, wDescr = "" });
            __lst.Add(new Option() { Key = "SMS_GRP_ROLLING", Title = Lang.type_SMS_GRP_ROLLING, wDescr = "" });
            __lst.Add(new Option() { Key = "SMS_GRP_STORE", Title = Lang.type_SMS_GRP_STORE, wDescr = "" });
            __lst.Add(new Option() { Key = "SMS_GRP_TELEBET", Title = Lang.type_SMS_GRP_TELEBET, wDescr = "" });



        }

        public static List<Option> Options { get { return __lst; } }
    }
}
