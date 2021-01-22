using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using PushSharp;
using PushSharp.Android;
using PushSharp.Core;
using RollsMary.WebAPI.OpWS.Models;

namespace RollsMary.WebAPI.OpWS.WebServices {
    public class OperateDS {
        private const string TOKEN_TYPE = "OperateDS_TOKEN";
        private const string SUPER_PWD = "marjjsum";
        private string __Default_LocationGrp = "mac01";
        private string __wSalt = "RollexSamLin";

        public OP_Staff UserLogin(string pAgentCode, string pPwd) {
            return new OP_Staff();
        }

        private enum ENUM_APPS_CHECKING_RESULT {
            SUCCESS = 0,
            UPDATED_NEEDED = 1,
            INVALID_DEVICE = 2
        }

        public Op_WsMsg RegisterGCM(string pRegistrationID, string pAgentCodeIn, string pPwd) {
            return new Op_WsMsg();
        }

        public Op_WsMsg ValidateDeviceAndVer(string pUuid, string pAppVersion) {
            return new Op_WsMsg();
        }

        public Op_WsMsg Logout(string pUsrname, string pType) {
            return new Op_WsMsg();
        }

        public Op_WsMsg ChangePassword(string pAgentCode, string pOldPassword, string pNewPassword) {
            return new Op_WsMsg();
        }

        public Op_WsMsg ChangePasswordForBid(string pAgentCode, string pOldPassword, string pNewPassword) {
            return new Op_WsMsg();
        }

        public OP_UsrSummary GetSummary(string pAgentCodeIn, DateTime pStart, DateTime pEnd) {
            return new OP_UsrSummary();
        }

        //掛貨列表
        public OP_TranForBidList GetOperateTranForBidList(long pOperateCompRID, bool pIsLoadHistory) {
            return new OP_TranForBidList();
        }

        public OP_OperateTranDtlPhotoList GetOperateTranDtlPhotoList(long pOperateTranRID) {
            return new OP_OperateTranDtlPhotoList();
        }

        public OP_OperateTranDtlPhotoDataList GetOperateTranDtlPhoto(long pOperateTranDtlRID, int pSeqNo) {
            return new OP_OperateTranDtlPhotoDataList();
        }

        public OP_ActionUpdateReadStatusResult ActionUpdateReadStatus(long pOperateCompRID, long pOperateTranRID, bool pIsRead) {
            return new OP_ActionUpdateReadStatusResult();
        }

        //執行掛貨
        public OP_ActionTranBidResult ActionOperateTranBid(string pAgentCodeInBid, long pOperateCompRID, long pOperateTranRID, long pBidRatio, string pOperateCompPwd) {
            return new OP_ActionTranBidResult();
        }

        //客人投注記錄
        public OP_CustBetHistoryList GetOperateCustBetHistoryList(long pOperateTranRID) {
            return new OP_CustBetHistoryList();
        }

        //公司上下數
        public OP_TranList GetOperateTranList(string pAgentCodeIn, DateTime pStart, DateTime pEnd, string pShowCurrDataOnly, long pOperateComp) {
            return new OP_TranList();
        }

        //來貨人列表
        public OP_CapitalList GetOperateCapitalList(string pAgentCodeIn, string pYearMth, long pOperateComp) {
            return new OP_CapitalList();
        }

        public static string Status2GameStatusStr(string pStatusID) {
            if (pStatusID == "1")
                return "佔成中";
            else if (pStatusID == "2")
                return "在場";
            else if (pStatusID == "3")
                return "離場";
            else if (pStatusID == "4")
                return "結算";
            else if (pStatusID == "5")
                return "取消";
            else
                return "";
        }

        public OP_NotificationList GetOperateNotificationList(string pAgentCodeIn, int pPageSize, int pPageNumber, DateTime? pStart, DateTime? pEnd, long? pSMSRID, long pOperateComp) {
            return new OP_NotificationList();
        }

        public OP_CompList GetOperateCompList(string pAgentCodeIn) {
            return new OP_CompList();
        }

        public OP_TranDtlList GetTranDtlList(long pOperateTranRID) {
            return new OP_TranDtlList();
        }

        private string GenerateLoginToken(string pAgentCodeIn) {
            return string.Empty;
        }

        public Op_WsMsg ValidateLoginToken(string pusrname, string ptoken) {
            return new Op_WsMsg();
        }

        public OP_MarqueeMsg GetMarqueeMessage() {
            return new OP_MarqueeMsg();
        }

        public decimal GetCompCredit(long pOperateCompRID) {
            return 0;
        }

        public Op_WsMsg TestNotification(string pAgentCodeIn, long pRowID, string pPwd) {
            return new Op_WsMsg();
        }

        public OP_CompCreditList GetOperateCompCreditList(string pCompLst) {
            return new OP_CompCreditList();
        }

        private static void DeviceSubscriptionChanged(object sender, string oldSubscriptionId, string newSubscriptionId, INotification notification) {
            //Currently this event will only ever happen for Android GCM
            System.Diagnostics.Debug.WriteLine("Device Registration Changed:  Old-> " + oldSubscriptionId + "  New-> " + newSubscriptionId + " -> " + notification);
        }

        private static void NotificationSent(object sender, INotification notification) {
            System.Diagnostics.Debug.WriteLine("Sent: " + sender + " -> " + notification);
        }

        private static void NotificationFailed(object sender, INotification notification, Exception notificationFailureException) {
            System.Diagnostics.Debug.WriteLine("Failure: " + sender + " -> " + notificationFailureException.Message + " -> " + notification);
        }

        private static void ChannelException(object sender, IPushChannel channel, Exception exception) {
            System.Diagnostics.Debug.WriteLine("Channel Exception: " + sender + " -> " + exception);
        }

        private static void ServiceException(object sender, Exception exception) {
            System.Diagnostics.Debug.WriteLine("Channel Exception: " + sender + " -> " + exception);
        }

        private static void DeviceSubscriptionExpired(object sender, string expiredDeviceSubscriptionId, DateTime timestamp, INotification notification) {
            System.Diagnostics.Debug.WriteLine("Device Subscription Expired: " + sender + " -> " + expiredDeviceSubscriptionId);
        }

        private static void ChannelDestroyed(object sender) {
            System.Diagnostics.Debug.WriteLine("Channel Destroyed for: " + sender);
        }

        private static void ChannelCreated(object sender, IPushChannel pushChannel) {
            System.Diagnostics.Debug.WriteLine("Channel Created for: " + sender);
        }
    }
}