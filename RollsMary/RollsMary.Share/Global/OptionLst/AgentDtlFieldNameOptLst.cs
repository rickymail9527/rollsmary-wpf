using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class AgentDtlFieldNameOptLst {
        private static List<Option> __lst = new List<Option>();

        static AgentDtlFieldNameOptLst() {
            //基本資料
            __lst.Add(new Option() { Key = "wSmallAmount", Title = Lang.wSmallAmount, wDescr = Lang.txtBasicInfo, KeyID = 0 });
            __lst.Add(new Option() { Key = "wIOUContractNo", Title = Lang.txtIOUContractNo, wDescr = Lang.txtBasicInfo, KeyID = 1 });
            __lst.Add(new Option() { Key = "wCreateDate", Title = Lang.wAgentCreateDate, wDescr = Lang.txtBasicInfo, KeyID = 2 });
            __lst.Add(new Option() { Key = "wShareJoinDate", Title = Lang.txtShareJoinDate, wDescr = Lang.txtBasicInfo, KeyID = 3 });
            __lst.Add(new Option() { Key = "wCName", Title = Lang.wCName, wDescr = Lang.txtBasicInfo, KeyID = 4 });
            __lst.Add(new Option() { Key = "wEName", Title = Lang.wEName, wDescr = Lang.txtBasicInfo, KeyID = 5 });
            __lst.Add(new Option() { Key = "wNickName", Title = Lang.wNickName, wDescr = Lang.txtBasicInfo, KeyID = 6 });
            __lst.Add(new Option() { Key = "wPinyin", Title = Lang.wPinyin, wDescr = Lang.txtBasicInfo, KeyID = 7 });
            __lst.Add(new Option() { Key = "wSex", Title = Lang.wSex, wDescr = Lang.txtBasicInfo, KeyID = 8 });
            __lst.Add(new Option() { Key = "wBirthDate", Title = Lang.wBirthDate, wDescr = Lang.txtBasicInfo, KeyID = 9 });
            __lst.Add(new Option() { Key = "wAgentType", Title = Lang.wAgentType, wDescr = Lang.txtBasicInfo, KeyID = 10 });
            __lst.Add(new Option() { Key = "wIsManualAgentType", Title = Lang.wIsManualAgentType, wDescr = Lang.txtBasicInfo, KeyID = 11 });
            __lst.Add(new Option() { Key = "wLevelType", Title = Lang.wLevelType, wDescr = Lang.txtBasicInfo, KeyID = 12 });
            __lst.Add(new Option() { Key = "wAgentTypeRemark", Title = Lang.txtAgentTypeRemark, wDescr = Lang.txtBasicInfo, KeyID = 13 });
            __lst.Add(new Option() { Key = "wAcctType", Title = Lang.txtAcctType, wDescr = Lang.txtBasicInfo, KeyID = 14 });
            __lst.Add(new Option() { Key = "wAppliedBy", Title = Lang.txtAppliedBy, wDescr = Lang.txtBasicInfo, KeyID = 15 });
            __lst.Add(new Option() { Key = "wLang1", Title = Lang.wLang1, wDescr = Lang.txtBasicInfo, KeyID = 16 });
            __lst.Add(new Option() { Key = "wAccountType", Title = Lang.wAccountType, wDescr = Lang.txtBasicInfo, KeyID = 17 });
            __lst.Add(new Option() { Key = "wWrittenLang", Title = Lang.wWrittenLang, wDescr = Lang.txtBasicInfo, KeyID = 18 });
            __lst.Add(new Option() { Key = "wContactMethod", Title = Lang.wContactMethod, wDescr = Lang.txtBasicInfo, KeyID = 19 });
            __lst.Add(new Option() { Key = "wStatus", Title = Lang.wStatus, wDescr = Lang.txtBasicInfo, KeyID = 20 });
            __lst.Add(new Option() { Key = "wTerminateDate", Title = Lang.wTerminateDate, wDescr = Lang.txtBasicInfo, KeyID = 21 });

            //聯絡資料
            __lst.Add(new Option() { Key = "wTel", Title = Lang.wTel, wDescr = Lang.txtAgentContactDetail, KeyID = 22 });
            __lst.Add(new Option() { Key = "wTelOther", Title = Lang.wTelOther, wDescr = Lang.txtAgentContactDetail, KeyID = 23 });

            __lst.Add(new Option() { Key = "TEL_GRP_", Title = "", wDescr = "", KeyID = 24 });
            __lst.Add(new Option() { Key = "SMS_GRP_", Title = "", wDescr = "", KeyID = 25 });

            __lst.Add(new Option() { Key = "wProvinceDesc", Title = Lang.wBirthNationality, wDescr = Lang.txtAgentContactDetail, KeyID = 26 });
            __lst.Add(new Option() { Key = "wPlaceOfIssueDesc", Title = Lang.txtPlaceOfIssue, wDescr = Lang.txtAgentContactDetail, KeyID = 27 });
            __lst.Add(new Option() { Key = "wCounty", Title = Lang.txtPermanentArea, wDescr = Lang.txtAgentContactDetail, KeyID = 28 });
            __lst.Add(new Option() { Key = "wCity", Title = Lang.txtPermanentCity, wDescr = Lang.txtAgentContactDetail, KeyID = 29 });
            __lst.Add(new Option() { Key = "wAddress", Title = Lang.wAddress, wDescr = Lang.txtAgentContactDetail, KeyID = 30 });
            // __lst.Add(new Option() { Key = "wNationality", Title = Lang.global_txtStateCountry_Label, wDescr = Lang.txtAgentContactDetail });
            __lst.Add(new Option() { Key = "wNationalityDesc", Title = Lang.global_txtStateCountry_Label, wDescr = Lang.txtAgentContactDetail, KeyID = 31 });
            __lst.Add(new Option() { Key = "wCountyDesc", Title = Lang.wCounty, wDescr = Lang.txtAgentContactDetail, KeyID = 32 });
            __lst.Add(new Option() { Key = "wCityDesc", Title = Lang.wCity, wDescr = Lang.txtAgentContactDetail, KeyID = 33 });
            __lst.Add(new Option() { Key = "wProvinceDesc", Title = Lang.wProvince, wDescr = Lang.txtAgentContactDetail, KeyID = 34 });

            //其他
            __lst.Add(new Option() { Key = "wRelateAgentCodeIn", Title = Lang.wRelatedAgentCodeIn, wDescr = Lang.txtOther, KeyID = 35 });
            __lst.Add(new Option() { Key = "wIntroducerCodeIn", Title = Lang.wIntroducerCodeIn1, wDescr = Lang.txtOther, KeyID = 36 });
            __lst.Add(new Option() { Key = "wIntroducerCodeIn2", Title = Lang.wIntroducerCodeIn2, wDescr = Lang.txtOther, KeyID = 37 });
            __lst.Add(new Option() { Key = "wIntroducerStaff", Title = Lang.wIntroducerStaff, wDescr = Lang.txtOther, KeyID = 38 });
            __lst.Add(new Option() { Key = "wFollowByUsrID", Title = Lang.txtStaffFollowLst, wDescr = Lang.txtOther, KeyID = 39 });
            __lst.Add(new Option() { Key = "wIDType", Title = Lang.wIDType, wDescr = Lang.txtOther, KeyID = 40 });
            __lst.Add(new Option() { Key = "wIDNo", Title = Lang.wIDNo, wDescr = Lang.txtOther, KeyID = 41 });
            __lst.Add(new Option() { Key = "wPassptExpiry", Title = Lang.global_txtIDExpireDate, wDescr = Lang.txtOther, KeyID = 42 });
            __lst.Add(new Option() { Key = "wEmail", Title = Lang.wEmail, wDescr = Lang.txtOther, KeyID = 43 });
            __lst.Add(new Option() { Key = "wSMS_Remark", Title = Lang.wSMS_Remark, wDescr = Lang.txtOther, KeyID = 44 });
            __lst.Add(new Option() { Key = "wQQ", Title = Lang.wQQ, wDescr = Lang.txtOther, KeyID = 45 });
            __lst.Add(new Option() { Key = "wWeChat", Title = Lang.wWeChat, wDescr = Lang.txtOther, KeyID = 46 });
            __lst.Add(new Option() { Key = "wWhatsapp", Title = Lang.wWhatsapp, wDescr = Lang.txtOther, KeyID = 47 });
            __lst.Add(new Option() { Key = "wLine", Title = Lang.wLine, wDescr = Lang.txtOther, KeyID = 48 });
            __lst.Add(new Option() { Key = "wOtherSocialMedia", Title = Lang.wOtherSocialMedia, wDescr = Lang.txtOther, KeyID = 49 });
            __lst.Add(new Option() { Key = "wOccupation", Title = Lang.wOccupation, wDescr = Lang.txtOther, KeyID = 50 });

            __lst.Add(new Option() { Key = "wPost", Title = Lang.wPost, wDescr = Lang.txtOther, KeyID = 51 });
            __lst.Add(new Option() { Key = "wAssetsReport", Title = Lang.wAssetsReport, wDescr = Lang.txtOther, KeyID = 52 });
            __lst.Add(new Option() { Key = "wAgentCreateAmt", Title = Lang.wAgentCreateAmt, wDescr = Lang.txtOther, KeyID = 53 });
            __lst.Add(new Option() { Key = "wIsBindingMobileSunApps", Title = Lang.txtIsBindingMobileSunApps, wDescr = Lang.txtOther, KeyID = 54 });
            __lst.Add(new Option() { Key = "wIsNameCardProvided", Title = Lang.txtIsNameCardProvided, wDescr = Lang.txtOther, KeyID = 55 });
            __lst.Add(new Option() { Key = "wExpTerminate", Title = Lang.wStopExt, wDescr = Lang.txtOther, KeyID = 56 });
            __lst.Add(new Option() { Key = "wOverseasVIPExp", Title = Lang.txtOverseasVIPExp, wDescr = Lang.txtOther, KeyID = 57 });
            __lst.Add(new Option() { Key = "wOverseasVIPExpDtl", Title = Lang.txtOverseasVIPExp, wDescr = Lang.txtOther, KeyID = 58 });

            __lst.Add(new Option() { Key = "wOverseasTimes", Title = Lang.txtNumberOfTimes, wDescr = Lang.txtOther, KeyID = 59 });
            __lst.Add(new Option() { Key = "wOverseasFrequency", Title = Lang.txtFrequency, wDescr = Lang.txtOther, KeyID = 60 });
            __lst.Add(new Option() { Key = "wOtherCageCredit", Title = Lang.txtOtherCageCredit, wDescr = Lang.txtOther, KeyID = 61 });
            __lst.Add(new Option() { Key = "wOtherCage", Title = Lang.txtOtherCage, wDescr = Lang.txtOther, KeyID = 62 });
            __lst.Add(new Option() { Key = "wOtherCageType", Title = Lang.txtOtherCageType, wDescr = Lang.txtOther, KeyID = 63 });
            __lst.Add(new Option() { Key = "wRelation", Title = Lang.txtRelation, wDescr = Lang.txtOther, KeyID = 64 });
            __lst.Add(new Option() { Key = "wRelativeName", Title = Lang.global_txtName, wDescr = Lang.txtOther, KeyID = 65 });
            __lst.Add(new Option() { Key = "wRelativeDepartment", Title = Lang.txtDept, wDescr = Lang.txtOther, KeyID = 66 });
            __lst.Add(new Option() { Key = "wTelebetCurrCode", Title = Lang.txtAgentTelbCurrency, wDescr = Lang.txtOther, KeyID = 67 });
            __lst.Add(new Option() { Key = "wTelbCashType", Title = Lang.txtCashType, wDescr = Lang.txtOther, KeyID = 68 });
            __lst.Add(new Option() { Key = "wOtherCageType", Title = Lang.txtOtherCageType, wDescr = Lang.txtOther, KeyID = 69 });
            __lst.Add(new Option() { Key = "wTelebetCurrCode", Title = Lang.txtAgentTelbCurrency, wDescr = Lang.txtOther, KeyID = 70 });
            __lst.Add(new Option() { Key = "wTelbCashType", Title = Lang.txtCashType, wDescr = Lang.txtOther, KeyID = 71 });

            __lst.Add(new Option() { Key = "wOverseasArea", Title = Lang.txtArea, wDescr = Lang.txtOther, KeyID = 72 });

            __lst.Add(new Option() { Key = "wReferrerProfileRID", Title = Lang.wReferrer, wDescr = Lang.txtOther, KeyID = 136 });



            //授權人
            __lst.Add(new Option() { Key = "wAuthIdentity", Title = Lang.wAuthIdentity, wDescr = Lang.AuthIdentityAUTH, KeyID = 73 });
            __lst.Add(new Option() { Key = "wAu_Comm", Title = Lang.wAuComm, wDescr = Lang.AuthIdentityAUTH, KeyID = 74 });
            __lst.Add(new Option() { Key = "wAu_Store", Title = Lang.wAuStore, wDescr = Lang.AuthIdentityAUTH, KeyID = 75 });
            __lst.Add(new Option() { Key = "wAu_IOU", Title = Lang.wAuIOU, wDescr = Lang.AuthIdentityAUTH, KeyID = 76 });
            __lst.Add(new Option() { Key = "wAuOther", Title = Lang.wAuOther, wDescr = Lang.AuthIdentityAUTH, KeyID = 77 });
            __lst.Add(new Option() { Key = "wAuOtherRemark", Title = Lang.wAuOther, wDescr = Lang.AuthIdentityAUTH, KeyID = 78 });
            __lst.Add(new Option() { Key = "wAu_ALL_Exp_Auth", Title = Lang.typeCRM_ALLBOOKING_Core, wDescr = Lang.AuthIdentityAUTH, KeyID = 79 });

            __lst.Add(new Option() { Key = "wAu_Room", Title = Lang.txtRoomNo, wDescr = Lang.AuthIdentityAUTH, KeyID = 80 });
            __lst.Add(new Option() { Key = "wAu_Free_Car", Title = Lang.txtAu_Free_Car, wDescr = Lang.AuthIdentityAUTH, KeyID = 81 });
            __lst.Add(new Option() { Key = "wAu_Charged_Car", Title = Lang.txtAu_Charged_Car, wDescr = Lang.AuthIdentityAUTH, KeyID = 82 });

            __lst.Add(new Option() { Key = "wAu_Place_Expense_Cate_F", Title = Lang.txtAu_Place_Expense_Cate_F, wDescr = Lang.AuthIdentityAUTH, KeyID = 83 });
            __lst.Add(new Option() { Key = "wAu_Signthe_Bill", Title = Lang.txtAu_Signthe_Bill, wDescr = Lang.AuthIdentityAUTH, KeyID = 83 });
            __lst.Add(new Option() { Key = "wAu_Boat", Title = Lang.txtAu_Boat, wDescr = Lang.AuthIdentityAUTH, KeyID = 84 });
            __lst.Add(new Option() { Key = "wAu_Show_Ticket", Title = Lang.ShowTic, wDescr = Lang.AuthIdentityAUTH, KeyID = 85 });
            __lst.Add(new Option() { Key = "wAu_Ticket", Title = Lang.AirTic, wDescr = Lang.AuthIdentityAUTH, KeyID = 86 });
            __lst.Add(new Option() { Key = "wAu_Flight", Title = Lang.wHelicopter, wDescr = Lang.AuthIdentityAUTH, KeyID = 87 });

            __lst.Add(new Option() { Key = "wAu_Private_Plane_Booking", Title = Lang.typePRIVATEPLANETICKET_Core, wDescr = Lang.AuthIdentityAUTH, KeyID = 88 });
            __lst.Add(new Option() { Key = "wAu_Checkin_Booking", Title = Lang.typeCHECK_IN_SERVICE_Core, wDescr = Lang.AuthIdentityAUTH, KeyID = 89 });
            __lst.Add(new Option() { Key = "wAu_Visa", Title = Lang.wIDType_VISA, wDescr = Lang.AuthIdentityAUTH, KeyID = 90 });
            __lst.Add(new Option() { Key = "wAu_Shopping", Title = Lang.wAuShopping, wDescr = Lang.AuthIdentityAUTH, KeyID = 91 });
            __lst.Add(new Option() { Key = "wAu_Yacht", Title = Lang.txtAu_Yacht, wDescr = Lang.AuthIdentityAUTH, KeyID = 92 });
            //__lst.Add(new Option() { Key = "wAu_Sun_Trip", Title = Lang.txtAu_Sun_Trip, wDescr = Lang.AuthIdentityAUTH, KeyID = 93 });
            __lst.Add(new Option() { Key = "wAu_Wallet", Title = Lang.txtAu_Wallet, wDescr = Lang.AuthIdentityAUTH, KeyID = 94 });
            __lst.Add(new Option() { Key = "wAu_Check_Point", Title = Lang.txtAu_Check_Point, wDescr = Lang.AuthIdentityAUTH, KeyID = 95 });

            __lst.Add(new Option() { Key = "wAuRemark", Title = Lang.txtRemarkTitle, wDescr = Lang.AuthIdentityAUTH, KeyID = 96 });
            __lst.Add(new Option() { Key = "wAuRemarkValue", Title = Lang.txtRemarkTitle, wDescr = Lang.AuthIdentityAUTH, KeyID = 97 });
            __lst.Add(new Option() { Key = "wExpireDatetime", Title = Lang.wEffectYearMth, wDescr = Lang.AuthIdentityAUTH, KeyID = 98 });

            //一般設定
            __lst.Add(new Option() { Key = "wRollSMSUnderAgent", Title = Lang.txtRollingSMSUnderAgent, wDescr = Lang.txtAgentGeneralLabel, KeyID = 99 });
            __lst.Add(new Option() { Key = "wLabelCashSecretPlay", Title = Lang.wLabelCashSecretPlay, wDescr = Lang.txtAgentGeneralLabel, KeyID = 100 });
            __lst.Add(new Option() { Key = "wLabelCreditSecretPlay", Title = Lang.wLabelCreditSecretPlay, wDescr = Lang.txtAgentGeneralLabel, KeyID = 101 });
            __lst.Add(new Option() { Key = "wLabelIsFreeMargin", Title = Lang.wLabelIsFreeMargin, wDescr = Lang.txtAgentGeneralLabel, KeyID = 102 });
            __lst.Add(new Option() { Key = "wIsExtGrp", Title = Lang.wIsExtGrp, wDescr = Lang.txtAgentGeneralLabel, KeyID = 103 });
            __lst.Add(new Option() { Key = "wSunAppTransferLimit", Title = Lang.wSunAppTransferLimit, wDescr = Lang.txtAgentGeneralLabel, KeyID = 132 });
            __lst.Add(new Option() { Key = "wIsSunAppTransfer", Title = Lang.wSunAppTransferLimit, wDescr = Lang.txtAgentGeneralLabel, KeyID = 135 });
            __lst.Add(new Option() { Key = "wIsCFTransfer", Title = Lang.wIsCFTransfer, wDescr = Lang.txtAgentGeneralLabel, KeyID = 139 });

            //特別設定
            __lst.Add(new Option() { Key = "wStoreLock", Title = Lang.wStoreLock, wDescr = Lang.txtAgentSpecialLabel, KeyID = 104 });
            __lst.Add(new Option() { Key = "wStoreNoInt", Title = Lang.wStoreNoInt, wDescr = Lang.txtAgentSpecialLabel, KeyID = 105 });
            __lst.Add(new Option() { Key = "wNoIVR", Title = Lang.wNoIVR, wDescr = Lang.txtAgentSpecialLabel, KeyID = 106 });
            __lst.Add(new Option() { Key = "wStoreNegative", Title = Lang.wStoreNegative, wDescr = Lang.txtAgentSpecialLabel, KeyID = 107 });
            __lst.Add(new Option() { Key = "wStoreNegativeAmt", Title = Lang.wStoreNegative, wDescr = Lang.txtAgentSpecialLabel, KeyID = 108 });
            __lst.Add(new Option() { Key = "wInternalUse", Title = Lang.wIsInternalUse, wDescr = Lang.txtAgentSpecialLabel, KeyID = 109 });
            __lst.Add(new Option() { Key = "wStoreOutPeriodLimit", Title = Lang.wStoreOutPeriodLimit, wDescr = Lang.txtAgentSpecialLabel, KeyID = 110 });
            __lst.Add(new Option() { Key = "wStoreOutPeriodLimitAmt", Title = Lang.wStoreOutPeriodLimit, wDescr = Lang.txtAgentSpecialLabel, KeyID = 111 });
            __lst.Add(new Option() { Key = "wStoreOutOneTimeLimit", Title = Lang.wStoreOutOneTimeLimit, wDescr = Lang.txtAgentSpecialLabel, KeyID = 112 });
            __lst.Add(new Option() { Key = "wStoreOutOneTimeLimitAmt", Title = Lang.wStoreOutOneTimeLimit, wDescr = Lang.txtAgentSpecialLabel, KeyID = 113 });
            __lst.Add(new Option() { Key = "wIsActivatePoker", Title = Lang.txtIsActivatePoker, wDescr = Lang.txtAgentSpecialLabel, KeyID = 114 });
            __lst.Add(new Option() { Key = "wIsInsurePoker", Title = Lang.txtIsInsurePoker, wDescr = Lang.txtAgentSpecialLabel, KeyID = 115 });
            __lst.Add(new Option() { Key = "wIsPokerMNotic", Title = Lang.txtIsPokerMNotic, wDescr = Lang.txtAgentSpecialLabel, KeyID = 116 });
            __lst.Add(new Option() { Key = "wExcludePokerComm", Title = Lang.txtExcludePokerComm, wDescr = Lang.txtAgentSpecialLabel, KeyID = 117 });

            //特別會員類型設定
            __lst.Add(new Option() { Key = "wIsSupremacy", Title = Lang.wIsSupremacy, wDescr = Lang.txtAgentSpecialAccountTypeLabel, KeyID = 118 });

            //SMS and TEL
            __lst.Add(new Option() { Key = "TEL_GRP_TEL", Title = "IVR", wDescr = "", KeyID = 119 });
            __lst.Add(new Option() { Key = "TEL_GRP_APP", Title = Lang.txtIsBindingMobileSunApps, wDescr = "", KeyID = 120 });
            __lst.Add(new Option() { Key = "TEL_GRP_OTHERS", Title = Lang.txtOther, wDescr = "", KeyID = 121 });

            __lst.Add(new Option() { Key = "SMS_GRP_ACCOUNT", Title = Lang.type_SMS_GRP_ACCOUNT, wDescr = "", KeyID = 122 });
            __lst.Add(new Option() { Key = "SMS_GRP_COMMISSION", Title = Lang.type_SMS_GRP_COMMISSION, wDescr = "", KeyID = 123 });
            __lst.Add(new Option() { Key = "SMS_GRP_EXPENSE", Title = Lang.type_SMS_GRP_EXPENSE, wDescr = "", KeyID = 124 });
            __lst.Add(new Option() { Key = "SMS_GRP_BOOKING", Title = Lang.type_SMS_GRP_BOOKING, wDescr = "", KeyID = 125 });
            __lst.Add(new Option() { Key = "SMS_GRP_IOU", Title = Lang.type_SMS_GRP_IOU, wDescr = "", KeyID = 126 });
            __lst.Add(new Option() { Key = "SMS_GRP_OTHER", Title = Lang.type_SMS_GRP_OTHER, wDescr = "", KeyID = 127 });
            __lst.Add(new Option() { Key = "SMS_GRP_PROMO", Title = Lang.type_SMS_GRP_PROMO, wDescr = "", KeyID = 128 });
            __lst.Add(new Option() { Key = "SMS_GRP_ROLLING", Title = Lang.type_SMS_GRP_ROLLING, wDescr = "", KeyID = 129 });
            __lst.Add(new Option() { Key = "SMS_GRP_STORE", Title = Lang.type_SMS_GRP_STORE, wDescr = "", KeyID = 130 });
            __lst.Add(new Option() { Key = "SMS_GRP_MTHINT", Title = Lang.type_SMS_GRP_MTHINT, wDescr = "", KeyID = 138 });
            __lst.Add(new Option() { Key = "SMS_GRP_TELEBET", Title = Lang.type_SMS_GRP_TELEBET, wDescr = "", KeyID = 131 });
            __lst.Add(new Option() { Key = "SMS_GRP_AGENTUPD", Title = Lang.type_SMS_GRP_AGENTUPD, wDescr = "", KeyID = 133 });


            __lst.Add(new Option() { Key = "wFreeHandlingFee", Title = Lang.txtFreeHandlingFee, wDescr = Lang.txtFreeHandlingFee, KeyID = 134 });

            __lst.Add(new Option() { Key = "wExcludeSMSNotice", Title = Lang.txtExcludeSMSNotice, wDescr = Lang.txtAgentSpecialLabel, KeyID = 137 });


            __lst.Add(new Option() { Key = "SMS_GRP_MTB", Title = Lang.type_SMS_GRP_MTB, wDescr = Lang.type_SMS_GRP_MTB, KeyID = 138 });


        }

        public static List<Option> Options { get { return __lst; } }
    }
}
