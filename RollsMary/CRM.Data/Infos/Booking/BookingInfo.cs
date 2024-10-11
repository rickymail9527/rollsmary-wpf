using AcsFabric.Data.Helper;
using CRM.Data.DataContext.BookingDataContext;
using CRM.Data.Helpers;
using CRM.Data.RequestModels.Booking;
using Newtonsoft.Json;
using Newtonsoft.Json.Converters;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using StackExchange.Redis;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.Linq;
using System.IO;
using System.Linq;
using System.Runtime.CompilerServices;
using System.Security.Cryptography;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading;
using System.Xml;
using System.Xml.Linq;
using System.Xml.Serialization;

namespace CRM.Data.Infos.Booking {
    public class BookingInfo {
        private readonly string crmConnectionString = CRM.Data.Properties.Settings.Default.CRMConnectionString;
        private readonly string crmrptConnectionString = CRM.Data.Properties.Settings.Default.CRMRptConnectionString;
        private readonly string crmdocConnectionString = CRM.Data.Properties.Settings.Default.CRM_DocConnectionString;
        private readonly string redisConnectionString = ConfigurationManager.AppSettings["RedisConn"];

        #region Health Checking
        public string HealthCheck() {
            try {
                if (AcsUtils.GetWebConfigValue("DisableIIS").ToUpper() == "Y") {
                    return "UNDER_MAINTENANCE";
                }

                using (var _dc = new BookingDataContext(crmConnectionString)) {

                }

                return "SUCCESS";
            } catch (Exception) {
                return "CANNOT_CONNECT_DB";
            }
        }
        #endregion

        #region Invoker
        private TResult DB_Invoke<TResult>(string pConnectionString, Func<BookingDataContext, TResult> pMethod, BaseRt pRt, ref string pMsg, [CallerMemberName] string pCallerMemberName = default(string)) {
            var _result = default(TResult);
            try {
                using (var _dc = new BookingDataContext(pConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _result = pMethod.Invoke(_dc);

                    pMsg = string.IsNullOrWhiteSpace(pMsg) ? "OK" : pMsg;
                }
            } catch (Exception e) {
                pMsg = e.Message;
                _result = default(TResult);
                AcsUtils.WriteEvtLog($"BookingInfo.{pCallerMemberName}", e);
            }

            return _result;
        }

        private List<TResult> CRM_Set<TResult>(Func<BookingDataContext, ISingleResult<TResult>> pMethod, BaseRt pRt, ref string pMsg, [CallerMemberName] string pCallerMemberName = default(string)) {
            return this.DB_Invoke(crmConnectionString, _dc => pMethod.Invoke(_dc)?.ToList(), pRt, ref pMsg, pCallerMemberName);
        }

        private List<TResult> CRM_Get<TResult>(Func<BookingDataContext, ISingleResult<TResult>> pMethod, BaseRt pRt, ref string pMsg, [CallerMemberName] string pCallerMemberName = default(string)) {
            return this.DB_Invoke(crmConnectionString, _dc => pMethod.Invoke(_dc)?.ToList(), pRt, ref pMsg, pCallerMemberName);
        }

        private int CRM_Get(Func<BookingDataContext, int> pMethod, BaseRt pRt, ref string pMsg, [CallerMemberName] string pCallerMemberName = default(string)) {
            return this.DB_Invoke(crmConnectionString, _dc => pMethod.Invoke(_dc), pRt, ref pMsg, pCallerMemberName);
        }

        private List<TResult> CRMDoc_Set<TResult>(Func<BookingDataContext, ISingleResult<TResult>> pMethod, BaseRt pRt, ref string pMsg, [CallerMemberName] string pCallerMemberName = default(string)) {
            return this.DB_Invoke(crmdocConnectionString, _dc => pMethod.Invoke(_dc)?.ToList(), pRt, ref pMsg, pCallerMemberName);
        }

        private List<TResult> CRMDoc_Get<TResult>(Func<BookingDataContext, ISingleResult<TResult>> pMethod, BaseRt pRt, ref string pMsg, [CallerMemberName] string pCallerMemberName = default(string)) {
            return this.DB_Invoke(crmdocConnectionString, _dc => pMethod.Invoke(_dc)?.ToList(), pRt, ref pMsg, pCallerMemberName);
        }
        #endregion

        #region Redis
        private class TokenModel {
            public DateTime Time { get; set; }

            public string Value { get; set; }
        }

        private class CacheModel<T> {
            public DateTime Time { get; set; }

            public T Value { get; set; }
        }

        private string MD5Encrypt(string value) {
            var _md5 = new MD5CryptoServiceProvider();
            var _buffer = _md5.ComputeHash(Encoding.UTF8.GetBytes(value));

            return string.Join("", _buffer.Select(x => x.ToString("x2")));
        }

        private TResult Redis_Invoke<TResult>(string pConnectionString, int pDBIndex, Func<IDatabase, TResult> pMethod) {
            using (var _redis = ConnectionMultiplexer.Connect(pConnectionString)) {
                var _db = _redis.GetDatabase(pDBIndex);
                return pMethod.Invoke(_db);
            }
        }

        private List<TResult> Redis_Get<TResult>(TokenModel pToken, int pTimeoutSeconds, Func<BookingDataContext, ISingleResult<TResult>> pMethod, BaseRt pRt, ref string pMsg, [CallerMemberName] string pCallerMemberName = default(string)) {
            var _msg = default(string);

            var result = this.Redis_Invoke(this.redisConnectionString, 5, _db => {
                _db.StringGet("rer");

                var _success = false; // 是否成功獲取Redis緩存
                var _result = default(List<TResult>);
                var _beginTime = DateTime.UtcNow;
                var _key = $"{MD5Encrypt(pCallerMemberName)}_{MD5Encrypt(pToken.Value)}";
                var _lockKey = $"{_key}_lock";
                var _valueKey = $"{_key}_value";
                int _lockExpirySeconds = 10;
                int _valueExpiryMinutes = 60;

                while (true) {
                    // 循環獲取鎖
                    if (_db.LockTake(_lockKey, 1, TimeSpan.FromSeconds(_lockExpirySeconds))) {
                        // 緩存Value
                        var _cacheValue = _db.StringGet(_valueKey);

                        if (_cacheValue.HasValue) {
                            var _jsonValue = _cacheValue.ToString();

                            if (!string.IsNullOrWhiteSpace(_jsonValue)) {
                                var _value = JsonConvert.DeserializeObject<CacheModel<List<TResult>>>(_jsonValue);
                                // 如果緩存時間大於獲取時間，直接返回緩存，否則Call SP重新獲取
                                if (_value.Time >= pToken.Time || _value.Time >= _beginTime) {
                                    _success = true;
                                    _result = _value.Value;
                                }
                            }
                        }

                        // 緩存沒有值或者太舊，重新獲取
                        if (!_success) {
                            _result = this.CRM_Get(pMethod, pRt, ref _msg, pCallerMemberName);

                            _msg = string.IsNullOrWhiteSpace(_msg) ? "OK" : _msg;

                            if (string.Compare(_msg, "OK", true) == 0) {
                                var _jsonValue = JsonConvert.SerializeObject(new CacheModel<List<TResult>> { Time = DateTime.UtcNow, Value = _result }, new IsoDateTimeConverter { DateTimeFormat = "yyyy-MM-dd HH:mm:ss.fffffff" });

                                _db.StringSet(_valueKey, _jsonValue, TimeSpan.FromMinutes(_valueExpiryMinutes));
                            }
                        }

                        _db.LockRelease(_lockKey, 1);

                        break;
                    } else {
                        // 不等待鎖，直接返回
                        if (pTimeoutSeconds <= 0)
                            break;

                        // 等待超時返回
                        if (DateTime.UtcNow.Subtract(_beginTime).TotalSeconds >= pTimeoutSeconds)
                            break;

                        Thread.Sleep(50);
                    }
                }

                return _result;
            });

            pMsg = string.IsNullOrWhiteSpace(_msg) ? "OK" : _msg;

            return result;
        }
        #endregion

        // 把SetBookingResult的幾個時間字符串轉換成DateTime（時區問題）
        private void CastBookingResultDateTime(SetBookingResult pBookingResult) {
            if (pBookingResult != null) {
                pBookingResult.wDebitDt = pBookingResult.wDebitDate.TryParse(pBookingResult.wDebitDt);
                pBookingResult.wCancelDt = pBookingResult.wCancelDate.TryParse(pBookingResult.wCancelDt);
                pBookingResult.wCancelDebitDt = pBookingResult.wCancelDebitDate.TryParse(pBookingResult.wCancelDebitDt);
                pBookingResult.wDepositDebitDt = pBookingResult.wDepositDebitDate.TryParse(pBookingResult.wDepositDebitDt);
                pBookingResult.wExpDt = pBookingResult.wExpDateTime.TryParse(pBookingResult.wExpDt);
            }
        }

        // 把SetPassengerDetailsResult的時間字符串轉換成DateTime（時區問題）
        private void CastPassengerResultDateTime(List<GetPassengerDetailsResult> pPassengerLst) {
            pPassengerLst?.ForEach(item => {
                item.wTakeOffDt = item.wTakeOffDtStr.TryParse(item.wTakeOffDt);
            });
        }

        public List<GetBookingResult> GetBooking(GetBookingRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetBooking(
                pRt.pBookingRid
            ), pRt, ref pMsg);

            _lst?.ForEach(item => {
                item.wExpDateTime = item.wExpDt.ToDateTimeString();
            });

            return _lst;
        }

        public List<GetVoucherByBookingRidResult> GetVoucherByBookingRid(GetVoucherByBookingRidRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetVoucherByBookingRid(
                pRt.pBookingRid
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetTicketCollectionByBookingRidResult> GetTicketCollectionByBookingRid(GetTicketCollectionByBookingRidRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetTicketCollectionByBookingRid(
                pRt.pBookingRid
            ), pRt, ref pMsg);

            _lst?.ForEach(item => {
                item.wCollDateTime = item.wCollDate?.ToDateTimeString();
            });

            return _lst;
        }

        public List<GetTicketCollectionPoint_BookingResult> GetTicketCollectionPoint(GetTicketCollectionPointRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetTicketCollectionPoint_Booking(
                pRt.pCode,
                pRt.pName,
                pRt.pStatus,
                pRt.bPageSize,
                pRt.bPageNum,
                pRt.bLangCd,
                pRt.pBookingType
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetRoute_BookingResult> GetRoute(GetRouteRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetRoute_Booking(
                pRt.pRouteFrom,
                pRt.pRouteTo,
                pRt.pVehicle,
                pRt.pStatus,
                pRt.bPageSize,
                pRt.bPageNum,
                pRt.bLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetAgentAuthList_ByAgentCodeInForPassenger_BookingResult> GetAgentAuthList_ByAgentCodeInForPassenger(GetAgentAuthList_ByAgentCodeInForPassengerRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetAgentAuthList_ByAgentCodeInForPassenger_Booking(
                pRt.pAgentCodeIn,
                pRt.pType,
                pRt.pStatus,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetMUsr_ById_BookingResult> GetMUsr_ById(GetMUsr_ByIdRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetMUsr_ById_Booking(
                pRt.pRowId,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetProgramAgentLstResult> GetProgramAgentLst(GetProgramAgentLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetProgramAgentLst(), pRt, ref pMsg);

            return _lst;
        }

        public List<GetProgramLstResult> GetProgramLst(GetProgramLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetProgramLst(pRt.pAgentCodeIn), pRt, ref pMsg);

            return _lst;
        }

        #region 其他消費
        public List<ActionBookingAdditionalExpensesResult> ActionBookingAdditionalExpenses(ActionBookingAdditionalExpensesRt pRt, ActionType pType, ref long? pBookingRid, ref int? pErrCode, ref string pMsg) {
            #region 時間轉換
            this.CastBookingResultDateTime(pRt.pBookingResult);
            #endregion

            XElement pXMLBooking = this.CastToXML(pRt.pBookingResult, "DataSet", "SetBookingResult"); ;
            XElement pXMLVoucher = this.CastToXML(pRt.pVoucherLst, "DataSet", "SeteVoucherResult");
            XElement pXMLAdditionalExpense = this.CastToXML(pRt.pAdditionalExpenseResult, "DataSet", "Record");

            long? _bookingRid = pBookingRid;
            int? _errCode = 0;
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.ActionBookingAdditionalExpenses(
                pXMLBooking,
                pXMLAdditionalExpense,
                pXMLVoucher,
                Utils.ParseActionType(pType),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                ref _bookingRid,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pBookingRid = _bookingRid;
            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetAdditionalExpenseByBookingRefRidResult> GetAdditionalExpenseByBookingRefRid(GetAdditionalExpenseByBookingRefRidRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetAdditionalExpenseByBookingRefRid(
                pRt.pBookingRefRid,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetAdditionalExpenseByBookingRidResult> GetAdditionalExpenseByBookingRid(GetAdditionalExpenseByBookingRidRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetAdditionalExpenseByBookingRid(
                pRt.pBookingRid,
                pRt.bPageSize,
                pRt.bPageNum,
                pRt.bLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetAdditionalExpenseByTravelPkgRidResult> GetAdditionalExpenseByTravelPkgRid(GetAdditionalExpenseByTravelPkgRidRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetAdditionalExpenseByTravelPkgRid(
                pRt.pTravelPkgRid,
                pRt.bPageSize,
                pRt.bPageNum,
                pRt.bLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetAdditionalExpenseLstResult> GetAdditionalExpenseLst(GetAdditionalExpenseLstRt pRt, ref string pMsg) {
            #region 時間轉換
            pRt.pFromDebitDt = pRt.pFromDt.TryParse(pRt.pFromDebitDt);
            pRt.pToDebitDt = pRt.pToDt.TryParse(pRt.pToDebitDt);
            #endregion

            XElement _debitCounterRidXML = null;
            if (pRt.pDebitCounterRidXML?.Count > 0)
                _debitCounterRidXML = XElement.Parse(Transform.ToXML(pRt.pDebitCounterRidXML).InnerXml);

            XElement _bookingStatusXML = null;
            if (pRt.pBookingStatusXML?.Count > 0)
                _bookingStatusXML = XElement.Parse(Transform.ToXML(pRt.pBookingStatusXML).InnerXml);

            var _lst = this.CRM_Get(_dc => _dc.GetAdditionalExpenseLst(
                pRt.pOrderNo,
                pRt.pFromDebitDt,
                pRt.pToDebitDt,
                pRt.pDebitAgentCodeIn,
                _debitCounterRidXML,
                pRt.pReqDeptCd,
                pRt.pFollowUpDeptCd,
                pRt.pExpenseType,
                pRt.pExpenseSubType,
                pRt.pRefNo,
                pRt.pReqAgentCodeIn,
                _bookingStatusXML,
                pRt.bSort,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetExpenseType_BookingResult> GetExpenseType(GetExpenseTypeRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetExpenseType_Booking(
                pRt.pExpenseCategory,
                pRt.pCode,
                pRt.pName,
                pRt.pStatus,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetExpenseSubtype_BookingResult> GetExpenseSubtype(GetExpenseSubtypeRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetExpenseSubtype_Booking(
                pRt.pExpenseTypeId.ToString(),
                pRt.pCode, pRt.pName,
                pRt.pStatus,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetSpaListResult> GetSpaList(GetSpaListRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetSpaList(
                pRt.pStatus
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region 門票
        public List<ActionBookingShowTicketResult> ActionBookingShowTicket(ActionBookingShowTicketRt pRt, ActionType type, long pBookingRid, ref int? pErrCode, ref string pMsg, ref long? wBookingRid, ref long? wBookingShowRid) {
            #region 時間轉換
            this.CastBookingResultDateTime(pRt.pBookingResult);

            if (pRt.pBookingShowResult != null) {
                pRt.pBookingShowResult.wGetTicketTime = pRt.pBookingShowResult.wGetTicketDateTime.TryParse(pRt.pBookingShowResult.wGetTicketTime);
                pRt.pBookingShowResult.wShowDt = pRt.pBookingShowResult.wShowDateTime.TryParse(pRt.pBookingShowResult.wShowDt);
            }

            if (pRt.pTicketCollectionResult != null) {
                pRt.pTicketCollectionResult.wCollDate = pRt.pTicketCollectionResult.wCollDateTime.TryParse(pRt.pTicketCollectionResult.wCollDate);
            }
            #endregion

            XElement pXMLBooking = this.CastToXML(pRt.pBookingResult, "DataSet", "SetBookingResult"); ;
            XElement pXMLShowTicketBooking = this.CastToXML(pRt.pBookingShowResult, "DataSet", "Record");
            XElement pXMLTicketCollection = this.CastToXML(pRt.pTicketCollectionResult, "DataSet", "SetTicketCollectionResult");
            XElement pXMLVoucher = this.CastToXML(pRt.pVoucherLst, "DataSet", "SeteVoucherResult");

            XElement pXMLBookingShowTicket = null;
            if (pRt.pShowTicketPriceLst?.Count > 0)
                pXMLBookingShowTicket = XElement.Parse(Transform.ToXML(pRt.pShowTicketPriceLst).InnerXml);

            long? _bookingRid = wBookingRid;
            long? _bookingShowRid = wBookingShowRid;
            int? _errCode = 0;
            var _msg = string.Empty;

            var _lst = this.CRM_Set(_dc => _dc.ActionBookingShowTicket(
                pXMLBooking,
                pXMLShowTicketBooking,
                pXMLBookingShowTicket,
                pXMLTicketCollection,
                pXMLVoucher,
                Utils.ParseActionType(type),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                pBookingRid,
                ref _bookingRid,
                ref _bookingShowRid,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            wBookingRid = _bookingRid;
            wBookingShowRid = _bookingShowRid;
            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;

        }

        public List<GetBookingShowByBookingRidResult> GetBookingShowByBookingRid(GetBookingShowByBookingRidRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetBookingShowByBookingRid(
                pRt.pBookingRid,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetBookingShowByTravelPkgRidResult> GetBookingShowByTravelPkgRid(GetBookingShowByTravelPkgRidRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetBookingShowByTravelPkgRid(
                pRt.pTravelPkgRid,
                pRt.bPageSize,
                pRt.bPageNum,
                pRt.bLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetBookingShowLstResult> GetBookingShowLst(GetBookingShowLstRt pRt, ref string pMsg) {
            #region 時間轉換
            pRt.pFromDebitDt = pRt.pFromDebitDate.TryParse(pRt.pFromDebitDt);
            pRt.pToDebitDt = pRt.pToDebitDate.TryParse(pRt.pToDebitDt);
            pRt.pFromShowDt = pRt.pFromShowDate.TryParse(pRt.pFromShowDt);
            pRt.pToShowDt = pRt.pToShowDate.TryParse(pRt.pToShowDt);
            #endregion

            XElement _debitCounterRidXML = null;
            if (pRt.pDebitCounterRidXML?.Count > 0)
                _debitCounterRidXML = XElement.Parse(Transform.ToXML(pRt.pDebitCounterRidXML).InnerXml);

            XElement _ticketCollectionCdXML = null;
            if (pRt.pTicketCollectionCdXML?.Count > 0)
                _ticketCollectionCdXML = XElement.Parse(Transform.ToXML(pRt.pTicketCollectionCdXML).InnerXml);

            XElement _bookingStatusXML = null;
            if (pRt.pBookingStatusXML?.Count > 0)
                _bookingStatusXML = XElement.Parse(Transform.ToXML(pRt.pBookingStatusXML).InnerXml);

            var _lst = this.CRM_Get(_dc => _dc.GetBookingShowLst(
                pRt.pRefNo,
                pRt.pHaveTicket,
                pRt.pFromDebitDt,
                pRt.pToDebitDt,
                pRt.pFromShowDt,
                pRt.pToShowDt,
                _ticketCollectionCdXML,
                pRt.pShowRid,
                pRt.pReqAgentCodeIn,
                pRt.pDebitAgentCodeIn,
                _debitCounterRidXML,
                pRt.pReqDeptCode,
                pRt.pFollowUpDeptCode,
                pRt.pIsTicketCollected,
                _bookingStatusXML,
                pRt.bSort,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetShowTicketPriceByBookingShowIdResult> GetShowTicketPriceByBookingShowId(GetShowTicketPriceByBookingShowIdRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetShowTicketPriceByBookingShowId(
                pRt.pShowRid,
                pRt.pBookingShowRid
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetShow_BookingResult> GetShow(GetShowRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetShow_Booking(
                pRt.pName,
                pRt.pStatus,
                pRt.bPageSize,
                pRt.bPageNum,
                pRt.bLangCd
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region 警察開路
        public List<ActionBookingLeadingResult> ActionBookingLeading(ActionBookingLeadingRt pRt, ActionType type, ref int? pErrCode, ref string pMsg, ref long? wBookingRid, ref long? wBookingLeadingRid) {
            #region 時間轉換
            this.CastBookingResultDateTime(pRt.pBookingResult);

            if (pRt.pBookingLeadingResult != null)
                pRt.pBookingLeadingResult.wStartDt = pRt.pBookingLeadingResult.wStartDateTime.TryParse(pRt.pBookingLeadingResult.wStartDt);
            #endregion

            XElement pXMLBooking = this.CastToXML(pRt.pBookingResult, "DataSet", "SetBookingResult"); ;
            XElement pXMLBookingLeading = this.CastToXML(pRt.pBookingLeadingResult, "DataSet", "Record");
            XElement pXMLVoucher = this.CastToXML(pRt.pVoucherLst, "DataSet", "SeteVoucherResult");

            long? _bookingRid = wBookingRid;
            long? _bookingLeadingRid = wBookingLeadingRid;
            int? _errCode = 0;
            var _msg = string.Empty;

            var _lst = this.CRM_Set(_dc => _dc.ActionBookingLeading(
                pXMLBooking,
                pXMLBookingLeading,
                pXMLVoucher,
                Utils.ParseActionType(type),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                ref _bookingRid,
                ref _bookingLeadingRid,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            wBookingRid = _bookingRid;
            wBookingLeadingRid = _bookingLeadingRid;
            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;
        }

        public List<GetBookingLeadingByBookingRidResult> GetBookingLeadingByBookingRid(GetBookingLeadingByBookingRidRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetBookingLeadingByBookingRid(
                pRt.pBookingRid,
                pRt.pLangCd
            ), pRt, ref pMsg);

            _lst?.ForEach(item => {
                item.wStartDateTime = item.wStartDt.ToDateTimeString();
            });

            return _lst;
        }

        public List<GetBookingLeadingByTravelPkgRidResult> GetBookingLeadingByTravelPkgRid(GetBookingLeadingByTravelPkgRidRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetBookingLeadingByTravelPkgRid(
                pRt.pTravelPkgRid,
                pRt.bPageSize,
                pRt.bPageNum,
                pRt.bLangCd
            ), pRt, ref pMsg);

            _lst?.ForEach(item => {
                item.wStartDateTime = item.wStartDt.ToDateTimeString();
            });

            return _lst;
        }

        public List<GetBookingLeadingLstResult> GetBookingLeadingLst(GetBookingLeadingLstRt pRt, ref string pMsg) {
            #region 時間轉換
            pRt.pFromDebitDt = pRt.pFromDebitDate.TryParse(pRt.pFromDebitDt);
            pRt.pToDebitDt = pRt.pToDebitDate.TryParse(pRt.pToDebitDt);
            #endregion

            XElement _debitCounterRidXML = null;
            if (pRt.pDebitCounterRidXML?.Count > 0)
                _debitCounterRidXML = XElement.Parse(Transform.ToXML(pRt.pDebitCounterRidXML).InnerXml);

            XElement _bookingStatusXML = null;
            if (pRt.pBookingStatusXML?.Count > 0)
                _bookingStatusXML = XElement.Parse(Transform.ToXML(pRt.pBookingStatusXML).InnerXml);

            var _lst = this.CRM_Get(_dc => _dc.GetBookingLeadingLst(
                pRt.pRefNo,
                pRt.pFromDebitDt,
                pRt.pToDebitDt,
                _debitCounterRidXML,
                pRt.pReqDeptCode,
                pRt.pFollowUpDeptCode,
                pRt.pDebitAgentCodeIn,
                pRt.pReqAgentCodeIn,
                pRt.pTravelAgencyRid,
                pRt.pOrderNo,
                pRt.pPaymentMethod,
                _bookingStatusXML,
                pRt.bSort,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;

        }
        #endregion

        #region 導遊
        public List<ActionBookingTourResult> ActionBookingTour(ActionBookingTourRt pRt, ActionType pType, ref int? pErrCode, ref string pMsg, ref long? wBookingRid, ref long? wBookingTourRid) {
            #region 時間轉換
            this.CastBookingResultDateTime(pRt.pBookingResult);
            this.CastPassengerResultDateTime(pRt.pPassengerLst);

            if (pRt.pBookingTourResult != null) {
                pRt.pBookingTourResult.wStartDt = pRt.pBookingTourResult.wStartDateTime.TryParse(pRt.pBookingTourResult.wStartDt);
                pRt.pBookingTourResult.wEndtDt = pRt.pBookingTourResult.wEndtDateTime.TryParse(pRt.pBookingTourResult.wEndtDt);
            }
            #endregion

            XElement pXMLBooking = this.CastToXML(pRt.pBookingResult, "DataSet", "SetBookingResult"); ;
            XElement pXMLBookingTour = this.CastToXML(pRt.pBookingTourResult, "DataSet", "Record");
            XElement pXMLPassengerDetails = this.CastToXML(pRt.pPassengerLst, "DataSet", "SetPassengerDetailsResult");
            XElement pXMLPassengerTravelDoc = this.CastToXML(pRt.pPassengerTravelDocLst, "DataSet", "SetPassengerTravelDocResult");
            XElement pXMLVoucher = this.CastToXML(pRt.pVoucherLst, "DataSet", "SeteVoucherResult");

            long? _bookingRid = wBookingRid;
            long? _bookingTourRid = wBookingTourRid;
            int? _errCode = 0;
            var _msg = string.Empty;

            var _lst = this.CRM_Set(_dc => _dc.ActionBookingTour(
                pXMLBooking,
                pXMLBookingTour,
                pXMLPassengerDetails,
                pXMLPassengerTravelDoc,
                pXMLVoucher,
                Utils.ParseActionType(pType),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                ref _bookingRid,
                ref _bookingTourRid,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            wBookingRid = _bookingRid;
            wBookingTourRid = _bookingTourRid;
            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;
        }

        public List<GetBookingTourGuideByBookingRidResult> GetBookingTourGuideByBookingRid(GetBookingTourGuideByBookingRidRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetBookingTourGuideByBookingRid(
                pRt.pBookingRid,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetBookingTourGuideByTravelPkgRidResult> GetBookingTourGuideByTravelPkgRid(GetBookingTourGuideByTravelPkgRidRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetBookingTourGuideByTravelPkgRid(
                pRt.pTravelPkgRid,
                pRt.bPageSize,
                pRt.bPageNum,
                pRt.bLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetBookingTourGuideLstResult> GetBookingTourGuideLst(GetBookingTourGuideLstRt pRt, ref string pMsg) {
            #region 時間轉換
            pRt.pFromDebitDt = pRt.pFromDebitDate.TryParse(pRt.pFromDebitDt);
            pRt.pToDebitDt = pRt.pToDebitDate.TryParse(pRt.pToDebitDt);
            pRt.pStartDt = pRt.pStartDate.TryParse(pRt.pStartDt);
            pRt.pEndtDt = pRt.pEndtDate.TryParse(pRt.pEndtDt);
            #endregion

            XElement _debitCounterRidXML = null;
            if (pRt.pDebitCounterRidXML?.Count > 0)
                _debitCounterRidXML = XElement.Parse(Transform.ToXML(pRt.pDebitCounterRidXML).InnerXml);

            XElement _bookingStatusXML = null;
            if (pRt.pBookingStatusXML?.Count > 0)
                _bookingStatusXML = XElement.Parse(Transform.ToXML(pRt.pBookingStatusXML).InnerXml);

            var _lst = this.CRM_Get(_dc => _dc.GetBookingTourGuideLst(
                pRt.pRefNo,
                pRt.pFromDebitDt,
                pRt.pToDebitDt,
                _debitCounterRidXML,
                pRt.pReqDeptCode,
                pRt.pFollowUpDeptCode,
                pRt.pDebitAgentCodeIn,
                pRt.pReqAgentCodeIn,
                pRt.pTravelAgencyRid,
                pRt.pRegion,
                pRt.pStartDt,
                pRt.pEndtDt,
                pRt.pOrderNo,
                pRt.pPaymentMethod,
                _bookingStatusXML,
                pRt.bSort,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region 機票
        public List<ActionBookingAirTicketResult> ActionBookingAirTicket(ActionBookingAirTicketRt pRt, ActionType pType, ref long? pBookingRid, ref int? pErrCode, ref string pMsg) {
            #region 時間轉換
            this.CastBookingResultDateTime(pRt.pBookingResult);
            this.CastPassengerResultDateTime(pRt.pPassengerLst);

            if (pRt.pBookingAirTicketResult != null)
                pRt.pBookingAirTicketResult.wExpiryDt = pRt.pBookingAirTicketResult.wExpiryDate.TryParse(pRt.pBookingAirTicketResult.wExpiryDt);

            pRt.pAirTicketRouteLst?.ForEach(item => {
                item.wTakeOffDt = Convert.ToDateTime(item.wTakeOffDateTime);
                item.wArrivalDt = Convert.ToDateTime(item.wArrivalDateTime);
            });
            #endregion

            XElement pXMLBooking = this.CastToXML(pRt.pBookingResult, "DataSet", "SetBookingResult"); ;
            XElement pXMLBookingAirTicket = this.CastToXML(pRt.pBookingAirTicketResult, "DataSet", "Record");
            XElement pXMLTicketCollection = this.CastToXML(pRt.pTicketCollectionResult, "DataSet", "SetTicketCollectionResult");
            XElement pXMLPassengerDetailsForAir = this.CastToXML(pRt.pPassengerLst, "DataSet", "SetPassengerDetailsResult");
            XElement pXMLVoucher = this.CastToXML(pRt.pVoucherLst, "DataSet", "SeteVoucherResult");
            XElement pXMLPassengerTravelDoc = this.CastToXML(pRt.pPassengerTravelDocLst, "DataSet", "SetPassengerTravelDocResult");
            //XElement pXMLAdditionalExpenses = this.CastToXML(pRt.pAdditionalExpensesResult, "DataSet", "AdditionalExpensesResult");

            XElement pXMLAirTicketRouteDtl = null;
            if (pRt.pAirTicketRouteLst?.Count > 0)
                pXMLAirTicketRouteDtl = XElement.Parse(Transform.ToXML(pRt.pAirTicketRouteLst).InnerXml.Replace("<Record ", "<GetAirTicketRouteLstResult "));

            long? _bookingRid = pBookingRid;
            int? _errCode = 0;
            var _msg = string.Empty;

            var _lst = this.CRM_Set(_dc => _dc.ActionBookingAirTicket(
                pXMLBooking,
                pXMLBookingAirTicket,
                pXMLTicketCollection,
                pXMLPassengerDetailsForAir,
                pXMLAirTicketRouteDtl,
                pXMLPassengerTravelDoc,
                pXMLVoucher,
                null,
                Utils.ParseActionType(pType),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                ref _bookingRid,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pBookingRid = _bookingRid;
            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;
        }

        public List<GetBookingAirTicketByBookingRidResult> GetBookingAirTicketByBookingRid(GetBookingAirTicketByBookingRidRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetBookingAirTicketByBookingRid(
                pRt.pBookingRid,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetBookingAirTicketByTravelPkgRidResult> GetBookingAirTicketByTravelPkgRid(GetBookingAirTicketByTravelPkgRidRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetBookingAirTicketByTravelPkgRid(
                pRt.pTravelPkgRid,
                pRt.bPageSize,
                pRt.bPageNum,
                pRt.bLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetBookingAirTicketLstResult> GetBookingAirTicketLst(GetBookingAirTicketLstRt pRt, ref string pMsg) {
            #region 時間轉換
            pRt.pFromDebitDt = pRt.pFromDebitDate.TryParse(pRt.pFromDebitDt);
            pRt.pToDebitDt = pRt.pToDebitDate.TryParse(pRt.pToDebitDt);
            pRt.pTakeOffDt = pRt.pTakeOffDate.TryParse(pRt.pTakeOffDt);
            pRt.pArrivalDt = pRt.pArrivalDate.TryParse(pRt.pArrivalDt);
            #endregion

            XElement _debitCounterRidXML = null;
            if (pRt.pDebitCounterRidXML?.Count > 0)
                _debitCounterRidXML = XElement.Parse(Transform.ToXML(pRt.pDebitCounterRidXML).InnerXml);

            XElement _ticketCollectionCdXML = null;
            if (pRt.pTicketCollectionCdXML?.Count > 0)
                _ticketCollectionCdXML = XElement.Parse(Transform.ToXML(pRt.pTicketCollectionCdXML).InnerXml);

            XElement _bookingStatusXML = null;
            if (pRt.pBookingStatusXML?.Count > 0)
                _bookingStatusXML = XElement.Parse(Transform.ToXML(pRt.pBookingStatusXML).InnerXml);

            var _lst = this.CRM_Get(_dc => _dc.GetBookingAirTicketLst(
                pRt.pRefNo,
                pRt.pFromDebitDt,
                pRt.pToDebitDt,
                _debitCounterRidXML,
                pRt.pReqDeptCode,
                pRt.pFollowUpDeptCode,
                pRt.pDebitAgentCodeIn,
                pRt.pReqAgentCodeIn,
                pRt.pTravelAgencyRid,
                pRt.pOrderNo,
                pRt.pFlightType,
                pRt.pDepartureAirportRid,
                pRt.pTakeOffDt,
                pRt.pArrivalAirportRid,
                pRt.pArrivalDt,
                _ticketCollectionCdXML,
                pRt.pPaymentMethod,
                pRt.pIsTicketCollected,
                _bookingStatusXML,
                pRt.bSort,
                pRt.bPageSize,
                pRt.bPageNum,
                pRt.bLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetAirTicketPassengerLstResult> GetAirTicketPassengerLst(GetAirTicketPassengerLstRt pRt, ref string pMsg) {
            #region 時間轉換
            pRt.pFromDebitDt = pRt.pFromDebitDate.TryParse(pRt.pFromDebitDt);
            pRt.pToDebitDt = pRt.pToDebitDate.TryParse(pRt.pToDebitDt);
            pRt.pDebitDt = pRt.pDebitDate.TryParse(pRt.pDebitDt);
            pRt.pTakeOffDt = pRt.pTakeOffDate.TryParse(pRt.pTakeOffDt);
            pRt.pArrivalnTakeOffDt = pRt.pArrivalnTakeOffDate.TryParse(pRt.pArrivalnTakeOffDt);
            pRt.pArrivalDt = pRt.pArrivalDate.TryParse(pRt.pArrivalDt);
            #endregion

            XElement _bookingStatusXML = null;
            if (pRt.pBookingStatusXML?.Count > 0)
                _bookingStatusXML = XElement.Parse(Transform.ToXML(pRt.pBookingStatusXML).InnerXml);

            var _lst = this.CRM_Get(_dc => _dc.GetAirTicketPassengerLst(
                pRt.pFromDebitDt,
                pRt.pToDebitDt,
                pRt.pDebitDt,
                pRt.pDebitAgentCodeIn,
                pRt.pReqAgentCodeIn,
                pRt.pRefNo,
                pRt.pSeqNo,
                pRt.pFlightType,
                pRt.pCName,
                pRt.pEName,
                pRt.pEnglishPinyin,
                pRt.pIDType,
                pRt.pIDNo,
                pRt.pDepartureAirportRid,
                pRt.pTakeOffDt,
                pRt.pArrivalnDepartAirportRid,
                pRt.pArrivalnTakeOffDt,
                pRt.pArrivalAirportRid,
                pRt.pArrivalDt,
                pRt.pDepartFlightNo,
                pRt.pClassCd,
                pRt.pIsCompAcc,
                _bookingStatusXML,
                pRt.bSort,
                pRt.bPageSize,
                pRt.bPageNum,
                pRt.bLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetAirTicketRouteLstResult> GetAirTicketRouteLst(GetAirTicketRouteLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetAirTicketRouteLst(
                pRt.pType,
                pRt.pTypeRid,
                pRt.pBookingRid,
                pRt.pStatus,
                pRt.pLangCd
            ), pRt, ref pMsg);

            _lst?.ForEach(item => {
                item.wTakeOffDateTime = item.wTakeOffDt.ToDateTimeString();
                item.wArrivalDateTime = item.wArrivalDt.ToDateTimeString();
            });

            return _lst;
        }
        #endregion

        #region 流動登機
        public List<ActionCheckInServiceResult> ActionCheckInService(ActionCheckInServiceRt pRt, ActionType pType, long? pBookingRid, ref int? pErrCode, ref string pMsg, ref long? wBookingRid, ref long? wTicketCollRid, ref long? wCheckinServiceRid) {
            #region 時間轉換
            this.CastBookingResultDateTime(pRt.pBookingResult);
            this.CastPassengerResultDateTime(pRt.pPassengerLst);

            if (pRt.pBookingCheckInServiceResult != null) {
                pRt.pBookingCheckInServiceResult.wArrivalDt = pRt.pBookingCheckInServiceResult.wArrivalDateTime.TryParse(pRt.pBookingCheckInServiceResult.wArrivalDt);
                pRt.pBookingCheckInServiceResult.wDepartDt = pRt.pBookingCheckInServiceResult.wDepartDateTime.TryParse(pRt.pBookingCheckInServiceResult.wDepartDt);
                pRt.pBookingCheckInServiceResult.wArrivalTimeToG15nG16 = pRt.pBookingCheckInServiceResult.wArrivalDateTimeToG15nG16.TryParse(pRt.pBookingCheckInServiceResult.wArrivalTimeToG15nG16);
            }

            if (pRt.pTicketCollectionResult != null) {
                pRt.pTicketCollectionResult.wCollDate = pRt.pTicketCollectionResult.wCollDateTime.TryParse(pRt.pTicketCollectionResult.wCollDate);
            }
            #endregion

            XElement pXMLBooking = this.CastToXML(pRt.pBookingResult, "DataSet", "SetBookingResult"); ;
            XElement pXMLCheckInService = this.CastToXML(pRt.pBookingCheckInServiceResult, "DataSet", "Record");
            XElement pXMLTicketCollection = this.CastToXML(pRt.pTicketCollectionResult, "DataSet", "SetTicketCollectionResult");
            XElement pXMLVoucher = this.CastToXML(pRt.pVoucherLst, "DataSet", "SeteVoucherResult");
            XElement pXMLPassenger = this.CastToXML(pRt.pPassengerLst, "DataSet", "SetPassengerDetailsResult");
            XElement pXMLPassengerTravelDoc = this.CastToXML(pRt.pPassengerTravelDocLst, "DataSet", "SetPassengerTravelDocResult");

            long? _bookingRid = wBookingRid;
            long? _checkinServiceRid = wCheckinServiceRid;
            long? _ticketCollRid = wTicketCollRid;
            int? _errCode = 0;
            var _msg = string.Empty;

            var _lst = this.CRM_Set(_dc => _dc.ActionCheckInService(
                pXMLBooking,
                pXMLVoucher,
                pXMLTicketCollection,
                pXMLCheckInService,
                pXMLPassenger,
                pXMLPassengerTravelDoc,
                Utils.ParseActionType(pType),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                pBookingRid,
                ref _bookingRid,
                ref _ticketCollRid,
                ref _checkinServiceRid,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            wBookingRid = _bookingRid;
            wCheckinServiceRid = _checkinServiceRid;
            wTicketCollRid = _ticketCollRid;
            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;
        }

        public List<GetBookingCheckInServiceByBookingRidResult> GetBookingCheckInServiceByBookingRid(GetBookingCheckInServiceByBookingRidRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetBookingCheckInServiceByBookingRid(
                pRt.pBookingRid,
                pRt.pLangCd
            ), pRt, ref pMsg);

            _lst?.ForEach(item => {
                item.wArrivalDateTime = item.wArrivalDt.ToDateTimeString();
                item.wDepartDateTime = item.wDepartDt.ToDateTimeString();
                item.wArrivalDateTimeToG15nG16 = item.wArrivalTimeToG15nG16.ToDateTimeString();
            });

            return _lst;
        }

        public List<GetBookingCheckInServiceByTravelPkgRidResult> GetBookingCheckInServiceByTravelPkgRid(GetBookingCheckInServiceByTravelPkgRidRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetBookingCheckInServiceByTravelPkgRid(
                pRt.pTravelPkgRid,
                pRt.pLangCd
            ), pRt, ref pMsg);

            _lst?.ForEach(item => {
                item.wArrivalDateTime = item.wArrivalDt.ToDateTimeString();
                item.wDepartDateTime = item.wDepartDt.ToDateTimeString();
                item.wArrivalDateTimeToG15nG16 = item.wArrivalTimeToG15nG16.ToDateTimeString();
            });

            return _lst;
        }

        public List<GetBookingCheckInServiceLstResult> GetBookingCheckInServiceLst(GetBookingCheckInServiceLstRt pRt, ref string pMsg) {
            #region 時間轉換
            pRt.pFromDebitDt = pRt.pFromDebitDate.TryParse(pRt.pFromDebitDt);
            pRt.pToDebitDt = pRt.pToDebitDate.TryParse(pRt.pToDebitDt);
            pRt.pDepartDt = pRt.pDepartDate.TryParse(pRt.pDepartDt);
            pRt.pArrivalTimeToG15nG16 = pRt.pArrivalTimeToG15nG16Date.TryParse(pRt.pArrivalTimeToG15nG16);
            #endregion

            XElement _debitCounterRidXML = null;
            if (pRt.pDebitCounterRidXML?.Count > 0)
                _debitCounterRidXML = XElement.Parse(Transform.ToXML(pRt.pDebitCounterRidXML).InnerXml);

            XElement _bookingStatusXML = null;
            if (pRt.pBookingStatusXML?.Count > 0)
                _bookingStatusXML = XElement.Parse(Transform.ToXML(pRt.pBookingStatusXML).InnerXml);

            var _lst = this.CRM_Get(_dc => _dc.GetBookingCheckInServiceLst(
                pRt.pRefNo,
                pRt.pFromDebitDt,
                pRt.pToDebitDt,
                _debitCounterRidXML,
                pRt.pReqDeptCode,
                pRt.pFollowUpDeptCode,
                pRt.pDebitAgentCodeIn,
                pRt.pReqAgentCodeIn,
                pRt.pSupplier,
                pRt.pFlightNo,
                pRt.pDepartDt,
                pRt.pArrivalTimeToG15nG16,
                pRt.pOrderNo,
                pRt.pVIPRoom,
                pRt.pPaymentMethod,
                _bookingStatusXML,
                pRt.bSort,
                pRt.bPageSize,
                pRt.bPageNum,
                pRt.bLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetCheckInPassengerLstResult> GetCheckInPassengerLst(GetCheckInPassengerLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetCheckInPassengerLst(
                pRt.pType,
                pRt.pStatus,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetAirticketDetailsByOrderNoResult> GetAirticketDetailsByOrderNo(GetAirTicketDetailsByOrderNoRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetAirticketDetailsByOrderNo(
                pRt.pOrderNo,
                pRt.pLangCd
            ), pRt, ref pMsg);

            _lst?.ForEach(item => {
                item.wArrivalDt = item.wArrivalDateTime?.ToDateTimeString();
                item.wDepartDt = item.wDepartureDateTime?.ToDateTimeString();
            });

            return _lst;
        }
        #endregion

        #region 機場服務
        public List<ActionBookingPickUpResult> ActionBookingPickUp(ActionBookingPickUpRt pRt, ActionType type, ref int? pErrCode, ref string pMsg, ref long? wBookingRid, ref long? wBookingPickUpRid) {
            #region 時間轉換
            this.CastBookingResultDateTime(pRt.pBookingResult);
            this.CastPassengerResultDateTime(pRt.pPassengerLst);

            if (pRt.pBookingPickUpResult != null) {
                pRt.pBookingPickUpResult.wApplyDt = pRt.pBookingPickUpResult.wApplyDateTime.TryParse(pRt.pBookingPickUpResult.wApplyDt);
                pRt.pBookingPickUpResult.wDepartDt = pRt.pBookingPickUpResult.wDepartDateTime.TryParse(pRt.pBookingPickUpResult.wDepartDt);
                pRt.pBookingPickUpResult.wArrivalDt = pRt.pBookingPickUpResult.wArrivalDateTime.TryParse(pRt.pBookingPickUpResult.wArrivalDt);
            }
            #endregion

            XElement pXMLBooking = this.CastToXML(pRt.pBookingResult, "DataSet", "SetBookingResult"); ;
            XElement pXMLBookingPickUp = this.CastToXML(pRt.pBookingPickUpResult, "DataSet", "Record");
            XElement pXMLPassengerDetail = this.CastToXML(pRt.pPassengerLst, "DataSet", "SetPassengerDetailsResult");
            XElement pXMLPassengerTravelDoc = this.CastToXML(pRt.pPassengerTravelDocLst, "DataSet", "SetPassengerTravelDocResult");
            XElement pXMLVoucher = this.CastToXML(pRt.pVoucherLst, "DataSet", "SeteVoucherResult");

            long? _bookingRid = wBookingRid;
            long? _bookingPickupRid = wBookingPickUpRid;
            int? _errCode = pErrCode;
            var _msg = pMsg;

            var _lst = this.CRM_Set(_dc => _dc.ActionBookingPickUp(
                pXMLBooking,
                pXMLBookingPickUp,
                pXMLPassengerDetail,
                pXMLPassengerTravelDoc,
                pXMLVoucher,
                Utils.ParseActionType(type),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                ref _bookingRid,
                ref _bookingPickupRid,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            wBookingRid = _bookingRid;
            wBookingPickUpRid = _bookingPickupRid;
            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;
        }

        public List<GetBookingPickUpByBookingRidResult> GetBookingPickUpByBookingRid(GetBookingPickUpByBookingRidRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetBookingPickUpByBookingRid(
                pRt.pBookingRid,
                pRt.pLangCd
            ), pRt, ref pMsg);

            _lst?.ForEach(item => {
                item.wArrivalDateTime = item.wArrivalDt.ToDateTimeString();
                item.wDepartDateTime = item.wDepartDt.ToDateTimeString();
                item.wApplyDateTime = item.wApplyDt.ToDateTimeString();
            });

            return _lst;
        }

        public List<GetBookingPickUpByTravelPkgRidResult> GetBookingPickUpByTravelPkgRid(GetBookingPickUpByTravelPkgRidRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetBookingPickUpByTravelPkgRid(
                pRt.pTravelPkgRid,
                pRt.pLangCd
            ), pRt, ref pMsg);

            _lst?.ForEach(item => {
                item.wArrivalDateTime = item.wArrivalDt.ToDateTimeString();
                item.wDepartDateTime = item.wDepartDt.ToDateTimeString();
                item.wApplyDateTime = item.wApplyDt.ToDateTimeString();
            });

            return _lst;
        }

        public List<GetBookingPickUpLstResult> GetBookingPickUpLst(GetBookingPickUpLstRt pRt, ref string pMsg) {
            #region 時間轉換
            pRt.pFromDebitDt = pRt.pFromDebitDate.TryParse(pRt.pFromDebitDt);
            pRt.pToDebitDt = pRt.pToDebitDate.TryParse(pRt.pToDebitDt);
            //2024-06-28 Osborn fix, OP#1305
            pRt.pFromApplyDt = pRt.pFromApplyDate.TryParse(pRt.pFromApplyDt);
            pRt.pToApplyDt = pRt.pToApplyDate.TryParse(pRt.pToApplyDt);
            #endregion

            XElement _debitCounterRidXML = null;
            if (pRt.pDebitCounterRidXML?.Count > 0)
                _debitCounterRidXML = XElement.Parse(Transform.ToXML(pRt.pDebitCounterRidXML).InnerXml);

            XElement _bookingStatusXML = null;
            if (pRt.pBookingStatusXML?.Count > 0)
                _bookingStatusXML = XElement.Parse(Transform.ToXML(pRt.pBookingStatusXML).InnerXml);
            //2024-06-28 Osborn fix, OP#1305
            var _lst = this.CRM_Get(_dc => _dc.GetBookingPickUpLst(
                pRt.pRefNo,
                pRt.pFromDebitDt,
                pRt.pToDebitDt,
                _debitCounterRidXML,
                pRt.pReqDeptCode,
                pRt.pFollowUpDeptCode,
                pRt.pDebitAgentCodeIn,
                pRt.pReqAgentCodeIn,
                pRt.pTravelAgencyRid,
                pRt.pOrderNo,
                pRt.pFromApplyDt,
                pRt.pToApplyDt,
                pRt.pServiceType,
                pRt.pPaymentMethod,
                _bookingStatusXML,
                pRt.bSort,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region 直升機
        public List<ActionBookingHeliResult> ActionBookingHeli(ActionBookingHeliRt pRt, ActionType pType, ref long? pBookingRid, ref int? pErrCode, ref string pMsg) {
            #region 時間轉換
            this.CastBookingResultDateTime(pRt.pBookingResult);
            this.CastPassengerResultDateTime(pRt.pPassengerLst);

            if (pRt.pBookingHeliResult != null)
                pRt.pBookingHeliResult.wDepartDt = pRt.pBookingHeliResult.wDepartDateTime.TryParse(pRt.pBookingHeliResult.wDepartDt);
            #endregion

            XElement pXMLBooking = this.CastToXML(pRt.pBookingResult, "DataSet", "SetBookingResult");
            XElement pXMLBookingHeli = this.CastToXML(pRt.pBookingHeliResult, "DataSet", "Record");
            XElement pXMLPassenger = this.CastToXML(pRt.pPassengerLst, "DataSet", "SetPassengerDetailsResult");
            XElement pXMLPassengerTravelDoc = this.CastToXML(pRt.pPassengerTravelDocLst, "DataSet", "SetPassengerTravelDocResult");
            //XElement pXMLAdditionalExpense = this.CastToXML(pRt.pAdditionalExpenses, "DataSet", "AdditionalExpensesResult");
            XElement pXMLVoucher = this.CastToXML(pRt.pVoucherLst, "DataSet", "SeteVoucherResult");

            long? _bookingRid = pBookingRid;
            int? _errCode = pErrCode;
            var _msg = string.Empty;

            var _lst = this.CRM_Set(_dc => _dc.ActionBookingHeli(
                pXMLBooking,
                pXMLBookingHeli,
                pXMLPassenger,
                pXMLPassengerTravelDoc,
                null,
                pXMLVoucher,
                Utils.ParseActionType(pType),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                ref _bookingRid,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pBookingRid = _bookingRid;
            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;
        }

        public List<GetBookingHeliByBookingRidResult> GetBookingHeliByBookingRid(GetBookingHeliByBookingRidRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetBookingHeliByBookingRid(
                pRt.pBookingRid,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetBookingHeliByTravelPkgRidResult> GetBookingHeliByTravelPkgRid(GetBookingHeliByTravelPkgRidRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetBookingHeliByTravelPkgRid(
                pRt.pTravelPkgRid,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetBookingHeliLstResult> GetBookingHeliLst(GetBookingHeliLstRt pRt, ref string pMsg) {
            #region 時間轉換
            pRt.pFromDebitDt = pRt.pFromDebitDate.TryParse(pRt.pFromDebitDt);
            pRt.pToDebitDt = pRt.pToDebitDate.TryParse(pRt.pToDebitDt);
            pRt.pFromDepartureDt = pRt.pFromDepartureDate.TryParse(pRt.pFromDepartureDt);
            pRt.pToDepartureDt = pRt.pToDepartureDate.TryParse(pRt.pToDepartureDt);
            pRt.pDebitDt = pRt.pDebitDate.TryParse(pRt.pDebitDt);
            #endregion

            XElement _debitCounterRidXML = null;
            if (pRt.pDebitCounterRidXML?.Count > 0)
                _debitCounterRidXML = XElement.Parse(Transform.ToXML(pRt.pDebitCounterRidXML).InnerXml);

            XElement _bookingStatusXML = null;
            if (pRt.pBookingStatusXML?.Count > 0)
                _bookingStatusXML = XElement.Parse(Transform.ToXML(pRt.pBookingStatusXML).InnerXml);

            var _lst = this.CRM_Get(_dc => _dc.GetBookingHeliLst(
                pRt.pOrderNo,
                pRt.pFromDebitDt,
                pRt.pToDebitDt,
                pRt.pFromDepartureDt,
                pRt.pToDepartureDt,
                pRt.pRouteRid,
                pRt.pDebitDt,
                pRt.pDebitAgentCodeIn,
                _debitCounterRidXML,
                pRt.pReqDeptCd,
                pRt.pFollowUpDeptCd,
                pRt.pRefNo,
                pRt.pReqAgentCodeIn,
                pRt.pBookingLocation,
                _bookingStatusXML,
                pRt.bSort,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum,
                pRt.pBookingRid
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region 船票
        public List<ActionBookingFerryResult> ActionBookingFerry(ActionBookingFerryRt pRt, ActionType pType, ref long? pBookingRid, ref int? pErrCode, ref string pMsg) {
            #region 時間轉換
            this.CastBookingResultDateTime(pRt.pBookingResult);
            this.CastPassengerResultDateTime(pRt.pPassengerLst);

            if (pRt.pBookingFerryResult != null) {
                pRt.pBookingFerryResult.wDepartDt = pRt.pBookingFerryResult.wDepartDtStr.TryParse(pRt.pBookingFerryResult.wDepartDt);
            }

            if (pRt.pTicketCollectionResult != null) {
                pRt.pTicketCollectionResult.wCollDate = pRt.pTicketCollectionResult.wCollDateTime.TryParse(pRt.pTicketCollectionResult.wCollDate);
            }
            #endregion

            XElement pXMLBooking = this.CastToXML(pRt.pBookingResult, "DataSet", "SetBookingResult"); ;
            XElement pXMLBookingFerry = this.CastToXML(pRt.pBookingFerryResult, "DataSet", "Record");
            XElement pXMLAllotmentTicket = this.CastToXML(pRt.pAllotmentTicketLst, "DataSet", "SetAllotmentTicketResult");
            XElement pXMLTicketCollection = this.CastToXML(pRt.pTicketCollectionResult, "DataSet", "SetTicketCollectionResult");
            XElement pXMLVoucher = this.CastToXML(pRt.pVoucherLst, "DataSet", "SeteVoucherResult");
            XElement pXMLPassenger = this.CastToXML(pRt.pPassengerLst, "DataSet", "SetPassengerDetailsResult");
            XElement pXMLPassengerTravelDoc = this.CastToXML(pRt.pPassengerTravelDocLst, "DataSet", "SetPassengerTravelDocResult");

            long? _bookingRid = pBookingRid;
            int? _errCode = pErrCode;
            var _msg = string.Empty;

            var _lst = this.CRM_Set(_dc => _dc.ActionBookingFerry(
                pXMLBooking,
                pXMLBookingFerry,
                pXMLAllotmentTicket,
                pXMLTicketCollection,
                pXMLVoucher,
                null,
                pXMLPassenger,
                pXMLPassengerTravelDoc,
                Utils.ParseActionType(pType),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                ref _bookingRid,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pBookingRid = _bookingRid;
            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;
        }

        public List<GetBookingFerryByBookingRidResult> GetBookingFerryByBookingRid(GetBookingFerryByBookingRidRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetBookingFerryByBookingRid(
                pRt.pBookingRid,
                pRt.pLangCd
            ), pRt, ref pMsg);

            // 把日期/时间转换成字符串，否则会出现时区问题
            _lst?.ForEach(item => {
                item.wDepartDtStr = item.wDepartDt?.ToDateTimeString();
            });

            return _lst; ;
        }

        public List<GetBookingFerryByTravelPkgRidResult> GetBookingFerryByTravelPkgRid(GetBookingFerryByTravelPkgRidRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetBookingFerryByTravelPkgRid(
                pRt.pTravelPkgRid,
                pRt.bPageSize,
                pRt.bPageNum,
                pRt.bLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetBookingFerryLstResult> GetBookingFerryLst(GetBookingFerryLstRt pRt, ref string pMsg) {
            #region 時間轉換
            pRt.pFromDebitDt = pRt.pFromDebitDate.TryParse(pRt.pFromDebitDt);
            pRt.pToDebitDt = pRt.pToDebitDate.TryParse(pRt.pToDebitDt);
            pRt.pFromDepartureDt = pRt.pFromDepartureDate.TryParse(pRt.pFromDepartureDt);
            pRt.pToDepartureDt = pRt.pToDepartureDate.TryParse(pRt.pToDepartureDt);
            pRt.pDebitDt = pRt.pDebitDate.TryParse(pRt.pDebitDt);
            #endregion

            XElement _debitCounterRidXML = null;
            if (pRt.pDebitCounterRidXML?.Count > 0)
                _debitCounterRidXML = XElement.Parse(Transform.ToXML(pRt.pDebitCounterRidXML).InnerXml);

            XElement _ticketCollectionCdXML = null;
            if (pRt.pTicketCollectionCdXML?.Count > 0)
                _ticketCollectionCdXML = XElement.Parse(Transform.ToXML(pRt.pTicketCollectionCdXML).InnerXml);

            XElement _ticketTypeXML = null;
            if (pRt.pTicketTypeXML?.Count > 0)
                _ticketTypeXML = XElement.Parse(Transform.ToXML(pRt.pTicketTypeXML).InnerXml);

            XElement _bookingStatusXML = null;
            if (pRt.pBookingStatusXML?.Count > 0)
                _bookingStatusXML = XElement.Parse(Transform.ToXML(pRt.pBookingStatusXML).InnerXml);

            var _lst = this.CRM_Get(_dc => _dc.GetBookingFerryLst(
                pRt.pOrderNo,
                pRt.pFromDebitDt,
                pRt.pToDebitDt,
                pRt.pFromDepartureDt,
                pRt.pToDepartureDt,
                pRt.pRouteRid,
                pRt.pDebitDt,
                pRt.pDebitAgentCodeIn,
                _debitCounterRidXML,
                pRt.pReqDeptCode,
                pRt.pFollowUpDeptCode,
                pRt.pClassCd,
                _ticketCollectionCdXML,
                pRt.pIsTicketCollected,
                pRt.pWaived, pRt.pRefNo,
                pRt.pReqAgentCodeIn,
                pRt.pTravelAgencyRid,
                _ticketTypeXML,
                pRt.pBookingRid,
                pRt.bSort,
                _bookingStatusXML,
                pRt.pURLType,
                pRt.bLangCd,
                pRt.bPageNum,
                pRt.bPageSize
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetTicketPricingResult> GetTicketPricing(GetTicketPricingRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetTicketPricing(
                pRt.pStartDate,
                pRt.pEndDate,
                pRt.pIsSpecialPeriod,
                pRt.pRouteId,
                pRt.pTicketType,
                pRt.pClassCd,
                pRt.pVehicleType,
                pRt.pStatus,
                pRt.bSort,
                pRt.bPageSize,
                pRt.bPageNum,
                pRt.bLangCd
            ), pRt, ref pMsg);


            return _lst;
        }

        public List<SetTicketPricingResult> SetTicketPricing(SetTicketPricingRt pRt, ActionType type, ref int? pErrCode, ref string pMsg, ref Int64? pRowId) {

            XElement pXML = null;
            if (pRt.pLst?.Count > 0)
                pXML = XElement.Parse(Transform.ToXML(pRt.pLst).InnerXml);

            var _rowId = pRowId;
            int? _errCode = pErrCode;
            var _msg = string.Empty;

            var _lst = this.CRM_Set(_dc => _dc.SetTicketPricing(
                pXML,
                Utils.ParseActionType(type),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                'N',
                ref _rowId,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pRowId = _rowId;
            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;
        }

        public List<GetAllotmentsofFerryRecordResult> GetAllotmentsofFerryRecord(GetAllotmentsofFerryRecordRt pRt, ref string pMsg) {

            XElement _counterRidXML = null;
            if (pRt.pCounterRidXML?.Count > 0)
                _counterRidXML = XElement.Parse(Transform.ToXML(pRt.pCounterRidXML).InnerXml);

            var _lst = this.CRM_Get(_dc => _dc.GetAllotmentsofFerryRecord(
                pRt.pRouteRid,
                pRt.pTicketType,
                pRt.pStatus,
                pRt.pIsVisibleCnt,
                _counterRidXML,
                pRt.pTicketNo,
                pRt.pInitialsTkt,
                pRt.bSort,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<SetAllotmentsofFerryRecordResult> SetAllotmentsofFerryRecord(SetAllotmentsofFerryRecordRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {

            XElement pXML = null;
            if (pRt.pLst?.Count > 0)
                pXML = XElement.Parse(Transform.ToXML(pRt.pLst).InnerXml);

            int? _errCode = 0;
            var _msg = string.Empty;

            var _lst = this.CRM_Set(_dc => _dc.SetAllotmentsofFerryRecord(
                pXML,
                Utils.ParseActionType(type),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                'N',
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;
        }

        public List<GetUpdateFerryHelicopterTicketsCostResult> GetUpdateFerryHelicopterTicketsCost(GetUpdateFerryHelicopterTicketsCostRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetUpdateFerryHelicopterTicketsCost(
                pRt.pTicketType,
                pRt.pStartDate,
                pRt.pEndDate,
                pRt.pRoute,
                pRt.pClassCd,
                pRt.pStatus,
                pRt.bPageSize,
                pRt.bPageNum,
                pRt.bLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<SetUpdateFerryHelicopterTicketsCostResult> SetUpdateFerryHelicopterTicketsCost(SetUpdateFerryHelicopterTicketsCostRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            XElement pXML = null;
            if (pRt.pLst?.Count > 0)
                pXML = XElement.Parse(Transform.ToXML(pRt.pLst).InnerXml);

            int? _errCode = 0;
            var _msg = string.Empty;

            var _lst = this.CRM_Set(_dc => _dc.SetUpdateFerryHelicopterTicketsCost(
                pXML,
                Utils.ParseActionType(type),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                'N',
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;
        }

        public List<GetAllotmentTicketResult> GetAllotmentTicket(GetAllotmentTicketRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetAllotmentTicket(
                pRt.pBookingRid,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<SetUnitPriceAndCostByRowIdResult> SetUnitPriceAndCostByRowId(SetUnitPriceAndCostByRowIdRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            int? _errCode = 0;
            var _msg = string.Empty;

            var _lst = this.CRM_Set(_dc => _dc.SetUnitPriceAndCostByRowId(
                pRt.bMainCompNo,
                pRt.pRowId,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;
        }

        public List<GetBookingFerryTicketsAllotmentLstResult> GetBookingFerryTicketsAllotmentLst(GetBookingFerryTicketsAllotmentLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetBookingFerryTicketsAllotmentLst(
                pRt.pRouteRid,
                pRt.pCounterRid,
                pRt.pFromTicketNo,
                pRt.pToTicketNo,
                pRt.pTicketType,
                pRt.pLangCd,
                pRt.pPageNum,
                pRt.pPageSize
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region 私人飛機
        public List<ActionBookingPrivatePlaneResult> ActionBookingPrivatePlane(ActionBookingPrivatePlaneRt pRt, ActionType pType, long pBookingRid, ref int? pErrCode, ref string pMsg, ref long? wBookingRid, ref long? wBookingPrivatePlaneRid) {
            #region 時間轉換
            this.CastBookingResultDateTime(pRt.pBookingResult);
            this.CastPassengerResultDateTime(pRt.pPassengerLst);

            pRt.pPrivatePlaneRouteLst?.ForEach(item => {
                item.wTakeOffDt = item.DepartureDateTime.TryParse(item.wTakeOffDt);
                item.wArrivalDt = item.ArrivalDateTime.TryParse(item.wArrivalDt);
            });
            #endregion

            XElement pXMLBooking = this.CastToXML(pRt.pBookingResult, "DataSet", "SetBookingResult"); ;
            XElement pXMLPrivatePlane = this.CastToXML(pRt.pBookingPrivatePlaneResult, "DataSet", "Record");
            XElement pXMLPassenger = this.CastToXML(pRt.pPassengerLst, "DataSet", "SetPassengerDetailsResult");
            XElement pXMLPassengerTravelDoc = this.CastToXML(pRt.pPassengerTravelDocLst, "DataSet", "SetPassengerTravelDocResult");
            XElement pXMLPrivatePlaneRouteDtl = this.CastToXML(pRt.pPrivatePlaneRouteLst, "DataSet", "SetPrivatePlaneRouteDtlResult");
            XElement pXMLVoucher = this.CastToXML(pRt.pVoucherLst, "DataSet", "SeteVoucherResult");
            //XElement pXMLAdditionalExpenses = this.CastToXML(pRt.pAdditionalExpenses, "DataSet", "AdditionalExpensesResult");

            long? _bookingRid = wBookingRid;
            long? _bookingPrivatePlaneRid = wBookingPrivatePlaneRid;
            int? _errCode = 0;
            var _msg = string.Empty;

            var _lst = this.CRM_Set(_dc => _dc.ActionBookingPrivatePlane(
                pXMLBooking,
                pXMLPrivatePlane,
                pXMLPrivatePlaneRouteDtl,
                pXMLPassenger,
                pXMLPassengerTravelDoc,
                null,
                pXMLVoucher,
                Utils.ParseActionType(pType),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                pBookingRid,
                ref _bookingRid,
                ref _bookingPrivatePlaneRid,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg); ;

            wBookingRid = _bookingRid;
            wBookingPrivatePlaneRid = _bookingPrivatePlaneRid;
            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;
        }

        public List<GetBookingPrivatePlaneByBookingRidResult> GetBookingPrivatePlaneByBookingRid(GetBookingPrivatePlaneByBookingRidRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetBookingPrivatePlaneByBookingRid(
                pRt.pBookingRid,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetBookingPrivatePlaneByTravelPkgRidResult> GetBookingPrivatePlaneByTravelPkgRid(GetBookingPrivatePlaneByTravelPkgRidRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetBookingPrivatePlaneByTravelPkgRid(
                pRt.pTravelPkgRid,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetBookingPrivatePlaneLstResult> GetBookingPrivatePlaneLst(GetBookingPrivatePlaneLstRt pRt, ref string pMsg) {
            #region 時間轉換
            pRt.pFromDebitDt = pRt.pFromDebitDate.TryParse(pRt.pFromDebitDt);
            pRt.pToDebitDt = pRt.pToDebitDate.TryParse(pRt.pToDebitDt);
            pRt.pTakeOffDt = pRt.pTakeOffDate.TryParse(pRt.pTakeOffDt);
            pRt.pArrivalDt = pRt.pArrivalDate.TryParse(pRt.pArrivalDt);
            #endregion

            XElement _debitCounterRidXML = null;
            if (pRt.pDebitCounterRidXML?.Count > 0)
                _debitCounterRidXML = XElement.Parse(Transform.ToXML(pRt.pDebitCounterRidXML).InnerXml);

            XElement _bookingStatusXML = null;
            if (pRt.pBookingStatusXML?.Count > 0)
                _bookingStatusXML = XElement.Parse(Transform.ToXML(pRt.pBookingStatusXML).InnerXml);

            var _lst = this.CRM_Get(_dc => _dc.GetBookingPrivatePlaneLst(
                pRt.pRefNo,
                pRt.pFromDebitDt,
                pRt.pToDebitDt,
                _debitCounterRidXML,
                pRt.pReqDeptCode,
                pRt.pFollowUpDeptCode,
                pRt.pDebitAgentCodeIn,
                pRt.pReqAgentCodeIn,
                pRt.pSupplier,
                pRt.pDepartureAirportRid,
                pRt.pTakeOffDt,
                pRt.pArrivalAirportRid,
                pRt.pArrivalDt,
                pRt.pPaymentMethod,
                pRt.pOrderNo,
                _bookingStatusXML,
                pRt.bSort,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum,
                pRt.pTravelPackageRid
            ), pRt, ref pMsg);


            return _lst;
        }

        public List<GetPrivatePlaneRouteDtlLstResult> GetPrivatePlaneRouteDtlLst(GetPrivatePlaneRouteDtlLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetPrivatePlaneRouteDtlLst(
                pRt.pBookingPrivatePlaneRid,
                pRt.pStatus,
                pRt.pLangCd
            ), pRt, ref pMsg);

            _lst?.ForEach(item => {
                item.ArrivalDateTime = item.wArrivalDt.ToDateTimeString();
                item.DepartureDateTime = item.wTakeOffDt.ToDateTimeString();
            });

            return _lst;
        }
        #endregion

        #region 簽證
        public List<ActionBookingVisaResult> ActionBookingVisa(ActionBookingVisaRt pRt, ActionType type, long pBookingRid, ref int? pErrCode, ref string pMsg, ref long? wBookingRid, ref long? wBookingVisaRid) {
            #region 時間轉換
            this.CastBookingResultDateTime(pRt.pBookingResult);
            this.CastPassengerResultDateTime(pRt.pPassengerLst);

            if (pRt.pBookingVisaResult != null) {
                pRt.pBookingVisaResult.wApplyDt = pRt.pBookingVisaResult.wApplyDateTime.TryParse(pRt.pBookingVisaResult.wApplyDt);
            }

            if (pRt.pVisaCollectionResult != null) {
                pRt.pVisaCollectionResult.wCollDate = pRt.pVisaCollectionResult.wCollDateTime.TryParse(pRt.pVisaCollectionResult.wCollDate);
            }
            #endregion

            XElement pXMLBooking = this.CastToXML(pRt.pBookingResult, "DataSet", "SetBookingResult"); ;
            XElement pXMLBookingVisa = this.CastToXML(pRt.pBookingVisaResult, "DataSet", "Record");
            XElement pXMLVisaCollection = this.CastToXML(pRt.pVisaCollectionResult, "DataSet", "Record");
            XElement pXMLPassenger = this.CastToXML(pRt.pPassengerLst, "DataSet", "SetPassengerDetailsResult");
            XElement pXMLPassengerTravelDoc = this.CastToXML(pRt.pPassengerTravelDocLst, "DataSet", "SetPassengerTravelDocResult");
            XElement pXMLVoucher = this.CastToXML(pRt.pVoucherLst, "DataSet", "SeteVoucherResult");

            long? _bookingRid = wBookingRid;
            long? _bookingVisaRid = wBookingVisaRid;
            int? _errCode = pErrCode;
            var _msg = string.Empty;

            var _lst = this.CRM_Set(_dc => _dc.ActionBookingVisa(
                pXMLBooking,
                pXMLBookingVisa,
                pXMLVisaCollection,
                pXMLPassenger,
                pXMLPassengerTravelDoc,
                pXMLVoucher,
                Utils.ParseActionType(type),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                pBookingRid,
                ref _bookingRid,
                ref _bookingVisaRid,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            wBookingRid = _bookingRid;
            wBookingVisaRid = _bookingVisaRid;
            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;
        }

        public List<GetBookingVisaByBookingRidResult> GetBookingVisaByBookingRid(GetBookingVisaByBookingRidRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetBookingVisaByBookingRid(
                pRt.pBookingRid,
                pRt.pLangCd
            ), pRt, ref pMsg);

            _lst?.ForEach(item => {
                item.wApplyDateTime = item.wApplyDt.ToDateTimeString();
            });

            return _lst;
        }

        public List<GetBookingVisaByTravelPkgRidResult> GetBookingVisaByTravelPkgRid(GetBookingVisaByTravelPkgRidRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetBookingVisaByTravelPkgRid(
                pRt.pTravelPkgRid,
                pRt.bPageSize,
                pRt.bPageNum,
                pRt.bLangCd
            ), pRt, ref pMsg);

            _lst?.ForEach(item => {
                item.wApplyDateTime = item.wApplyDt.ToDateTimeString();
            });

            return _lst;
        }

        public List<GetBookingVisaLstResult> GetBookingVisaLst(GetBookingVisaLstRt pRt, ref string pMsg) {
            #region 時間轉換
            pRt.pFromDebitDt = pRt.pFromDebitDate.TryParse(pRt.pFromDebitDt);
            pRt.pToDebitDt = pRt.pToDebitDate.TryParse(pRt.pToDebitDt);
            pRt.pApplyDt = pRt.pApplyDate.TryParse(pRt.pApplyDt);
            #endregion

            XElement _debitCounterRidXML = null;
            if (pRt.pDebitCounterRidXML?.Count > 0)
                _debitCounterRidXML = XElement.Parse(Transform.ToXML(pRt.pDebitCounterRidXML).InnerXml);

            XElement _ticketCollectionCdXML = null;
            if (pRt.pTicketCollectionCdXML?.Count > 0)
                _ticketCollectionCdXML = XElement.Parse(Transform.ToXML(pRt.pTicketCollectionCdXML).InnerXml);

            XElement _bookingStatusXML = null;
            if (pRt.pBookingStatusXML?.Count > 0)
                _bookingStatusXML = XElement.Parse(Transform.ToXML(pRt.pBookingStatusXML).InnerXml);

            var _lst = this.CRM_Get(_dc => _dc.GetBookingVisaLst(
                pRt.pRefNo,
                pRt.pFromDebitDt,
                pRt.pToDebitDt,
                _debitCounterRidXML,
                pRt.pReqDeptCode,
                pRt.pFollowUpDeptCode,
                pRt.pDebitAgentCodeIn,
                pRt.pReqAgentCodeIn,
                pRt.pTravelAgencyRid,
                pRt.pApplyDt,
                pRt.pPlaceOfIssue,
                pRt.pPaymentMethod,
                _ticketCollectionCdXML,
                pRt.pIsTicketCollected,
                _bookingStatusXML,
                pRt.bSort,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum,
                pRt.pBookingRid,
                pRt.pTravelPackageRid,
                pRt.pTravelPackageStatus,
                pRt.pProcessStatus
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetVisaCollectionResult> GetVisaCollection(GetVisaCollectionRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetVisaCollection(
                pRt.pBookingRid
            ), pRt, ref pMsg);

            _lst?.ForEach(item => {
                item.wCollDateTime = item.wCollDate?.ToDateTimeString();
            });

            return _lst;
        }
        #endregion

        #region 旅遊套票
        public List<ActionBookingTravelPackageResult> ActionBookingTravelPackage(ActionBookingTravelPkgRt pRt, ActionType type, ref long? wBookingRid, ref long? wBookingTravelPkgRid, ref int? pErrCode, ref string pMsg) {
            #region 時間轉換
            this.CastBookingResultDateTime(pRt.pBookingResult);
            this.CastPassengerResultDateTime(pRt.pPassengerLst);

            if (!string.IsNullOrWhiteSpace(pRt.pBookingTravelPkgResult?.wStartDate) && Convert.ToDateTime(pRt.pBookingTravelPkgResult.wStartDate) != DateTime.MinValue)
                pRt.pBookingTravelPkgResult.wStartDt = Convert.ToDateTime(pRt.pBookingTravelPkgResult.wStartDate);

            if (!string.IsNullOrWhiteSpace(pRt.pBookingTravelPkgResult?.wEndDate) && Convert.ToDateTime(pRt.pBookingTravelPkgResult.wEndDate) != DateTime.MinValue)
                pRt.pBookingTravelPkgResult.wEndDt = Convert.ToDateTime(pRt.pBookingTravelPkgResult.wEndDate);
            #endregion

            XElement pXMLBooking = this.CastToXML(pRt.pBookingResult, "DataSet", "SetBookingResult"); ;
            XElement pXMLBookingTravelPkg = this.CastToXML(pRt.pBookingTravelPkgResult, "DataSet", "Record");
            XElement pXMLPassenger = this.CastToXML(pRt.pPassengerLst, "DataSet", "SetPassengerDetailsResult");
            XElement pXMLPassengerTravelDoc = this.CastToXML(pRt.pPassengerTravelDocLst, "DataSet", "SetPassengerTravelDocResult");
            XElement pXMLVoucher = this.CastToXML(pRt.pVoucherLst, "DataSet", "SeteVoucherResult");

            long? _bookingRid = wBookingRid;
            long? _bookingTravelPkgRid = wBookingTravelPkgRid;
            int? _errCode = 0;
            var _msg = string.Empty;

            var _lst = this.CRM_Set(_dc => _dc.ActionBookingTravelPackage(
                pXMLBooking,
                pXMLBookingTravelPkg,
                pXMLPassenger,
                pXMLPassengerTravelDoc,
                pXMLVoucher,
                Utils.ParseActionType(type),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                ref _bookingRid,
                ref _bookingTravelPkgRid,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            wBookingRid = _bookingRid;
            wBookingTravelPkgRid = _bookingTravelPkgRid;
            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;
        }

        public List<GetBookingTravelPackageByBookingRidResult> GetBookingTravelPackageByBookingRid(GetBookingTravelPkgByBookingRidRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetBookingTravelPackageByBookingRid(
                pRt.pBookingRid,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetBookingTravelPackageLstResult> GetBookingTravelPackageLst(GetBookingTravelPkgLstRt pRt, ref string pMsg) {
            #region 時間轉換
            pRt.pFromDebitDt = pRt.pFromDebitDate.TryParse(pRt.pFromDebitDt);
            pRt.pToDebitDt = pRt.pToDebitDate.TryParse(pRt.pToDebitDt);
            pRt.pStartDt = pRt.pStartDate.TryParse(pRt.pStartDt);
            pRt.pEndDt = pRt.pEndDate.TryParse(pRt.pEndDt);
            #endregion

            XElement _debitCounterRidXML = null;
            if (pRt.pDebitCounterRidXML?.Count > 0)
                _debitCounterRidXML = XElement.Parse(Transform.ToXML(pRt.pDebitCounterRidXML).InnerXml);

            XElement _bookingStatusXML = null;
            if (pRt.pBookingStatusXML?.Count > 0)
                _bookingStatusXML = XElement.Parse(Transform.ToXML(pRt.pBookingStatusXML).InnerXml);

            var _lst = this.CRM_Get(_dc => _dc.GetBookingTravelPackageLst(
                pRt.pRefNo,
                pRt.pFromDebitDt,
                pRt.pToDebitDt,
                _debitCounterRidXML,
                pRt.pReqDeptCode,
                pRt.pFollowUpDeptCode,
                pRt.pDebitAgentCodeIn,
                pRt.pReqAgentCodeIn,
                pRt.pTravelAgencyRid,
                pRt.pDeptCd,
                pRt.pPaymentMethod,
                pRt.pStartDt,
                pRt.pEndDt,
                pRt.pDestCd,
                pRt.pPkgTypeCd,
                _bookingStatusXML,
                pRt.bSort,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetTravelPackageTypeLstResult> GetTravelPackageTypeLst(GetTravelPackageTypeLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetTravelPackageTypeLst(
                pRt.pStatus,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region 餐廳
        public List<ActionBookingRestaurantResult> ActionBookingRestaurant(ActionBookingRestaurantRt pRt, ActionType pType, long pBookingRid, ref int? pErrCode, ref string pMsg, ref long? wBookingRid, ref long? wBookingRestaurantRid, ref string wBookingRefNo) {
            #region 時間轉換
            this.CastBookingResultDateTime(pRt.pBookingResult);

            if (pRt.pBookingRestaurantResult != null) {
                pRt.pBookingRestaurantResult.wBookingDt = pRt.pBookingRestaurantResult.wBookingDateTime.TryParse(pRt.pBookingRestaurantResult.wBookingDt);
            }
            #endregion

            XElement pXMLBooking = this.CastToXML(pRt.pBookingResult, "DataSet", "SetBookingResult");
            XElement pXMLBookingRestaurant = this.CastToXML(pRt.pBookingRestaurantResult, "DataSet", "Record");

            long? _bookingRid = wBookingRid;
            long? _bookingRestaurantRid = wBookingRestaurantRid;
            var _bookingRefNo = wBookingRefNo;
            int? _errCode = 0;
            var _msg = string.Empty;

            var _lst = this.CRM_Set(_dc => _dc.ActionBookingRestaurant(
                pXMLBooking,
                pXMLBookingRestaurant,
                Utils.ParseActionType(pType),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                pBookingRid,
                ref _bookingRid,
                ref _bookingRestaurantRid,
                ref _bookingRefNo,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            wBookingRid = _bookingRid;
            wBookingRestaurantRid = _bookingRestaurantRid;
            wBookingRefNo = _bookingRefNo;
            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;
        }

        public List<GetBookingRestaurantByBookingRidResult> GetBookingRestaurantByBookingRid(GetBookingRestaurantByBookingRidRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetBookingRestaurantByBookingRid(
                pRt.pBookingRid,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetBookingRestaurantByTravelPkgRidResult> GetBookingRestaurantByTravelPkgRid(GetBookingRestaurantByTravelPkgRidRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetBookingRestaurantByTravelPkgRid(
                pRt.pTravelPkgRid,
                pRt.bPageSize,
                pRt.bPageNum,
                pRt.bLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetBookingRestaurantLstResult> GetBookingRestaurantLst(GetBookingRestaurantLstRt pRt, ref string pMsg) {
            #region 時間轉換
            pRt.pFromDt = pRt.pFromDate.TryParse(pRt.pFromDt);
            pRt.pToDt = pRt.pToDate.TryParse(pRt.pToDt);
            pRt.pDebitDt = pRt.pDebitDate.TryParse(pRt.pDebitDt);
            pRt.pBookingDt = pRt.pBookingDate.TryParse(pRt.pBookingDt);
            #endregion

            XElement _debitCounterRidXML = null;
            if (pRt.pDebitCounterRidXML?.Count > 0)
                _debitCounterRidXML = XElement.Parse(Transform.ToXML(pRt.pDebitCounterRidXML).InnerXml);

            XElement _bookingStatusXML = null;
            if (pRt.pBookingStatusXML?.Count > 0)
                _bookingStatusXML = XElement.Parse(Transform.ToXML(pRt.pBookingStatusXML).InnerXml);

            var _lst = this.CRM_Get(_dc => _dc.GetBookingRestaurantLst(
                pRt.pRefNo,
                pRt.pFromDt,
                pRt.pToDt,
                _debitCounterRidXML,
                pRt.pDebitAgentCodeIn,
                pRt.pDebitDt,
                pRt.pReqDeptCd,
                pRt.pFollowUpDeptCd,
                pRt.pReqAgentCodeIn,
                pRt.pBookingDt,
                _bookingStatusXML,
                pRt.bSort,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetRestaurantSettings_BookingResult> GetRestaurantSettings(GetRestaurantSettingsRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetRestaurantSettings_Booking(
                pRt.pStatus,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetRestaurantSettingByName_BookingResult> GetRestaurantSettingByName(GetRestaurantSettingByNameRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetRestaurantSettingByName_Booking(
                pRt.pRestaurantName,
                pRt.pRowId,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region 酒店查詢
        public List<ActionHotelBookingRequestResult> ActionHotelBookingRequest(ActionHotelBookingRequestRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            #region 時間轉換
            if (pRt.pHotelRequestResult != null) {
                pRt.pHotelRequestResult.wStartDate = pRt.pHotelRequestResult.wStartDt.TryParse(pRt.pHotelRequestResult.wStartDate);
                pRt.pHotelRequestResult.wEndDate = pRt.pHotelRequestResult.wEndDt.TryParse(pRt.pHotelRequestResult.wEndDate);
            }
            #endregion

            XElement pXMLHotelBookingRequest = this.CastToXML(pRt.pHotelRequestResult, "DataSet", "Record");
            XElement pXMLHotelBookingRequestDtl = this.CastToXML(pRt.pHotelRequestDtlLst, "DataSet", "Record");

            int? _errCode = 0;
            var _msg = string.Empty;

            var _lst = this.CRM_Set(_dc => _dc.ActionHotelBookingRequest(
                pXMLHotelBookingRequest,
                pXMLHotelBookingRequestDtl,
                Utils.ParseActionType(type),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;
        }

        public List<GetHotelBookingRequestResult> GetHotelBookingRequest(GetHotelBookingRequestRt pRt, ref string pMsg) {
            #region 時間轉換
            pRt.pCrtDt = pRt.pCrtDate.TryParse(pRt.pCrtDt);
            pRt.pStartDate = pRt.pStartDt.TryParse(pRt.pStartDate);
            pRt.pFromStartDate = pRt.pFromStartDt.TryParse(pRt.pFromStartDate);
            pRt.pToStartDate = pRt.pToStartDt.TryParse(pRt.pToStartDate);
            #endregion

            XElement _reqCounterRidXML = null;
            if (pRt.pReqCounterRidXML?.Count > 0)
                _reqCounterRidXML = XElement.Parse(Transform.ToXML(pRt.pReqCounterRidXML).InnerXml);

            XElement _statusXML = null;
            if (pRt.pStatusXML?.Count > 0)
                _statusXML = XElement.Parse(Transform.ToXML(pRt.pStatusXML).InnerXml);

            var _lst = this.CRM_Get(_dc => _dc.GetHotelBookingRequest(
                pRt.pCrtDt,
                _reqCounterRidXML,
                pRt.pReqAgentCodeIn,
                pRt.pRegion,
                pRt.pIsRejected,
                pRt.pHotelRequest,
                pRt.pHotelRequestRid,
                pRt.pNumberOfRoom,
                pRt.pStartDate,
                pRt.pFromStartDate,
                pRt.pToStartDate,
                pRt.pCounterRid,
                pRt.pIsAgentHotel,
                _statusXML,
                pRt.bSort,
                pRt.bPageSize,
                pRt.pTaskType,
                pRt.bPageNum,
                pRt.bLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetAssignedRoomBookingDetailsResult> GetAssignedRoomBookingDetails(GetAssignedRoomBookingDetailsRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetAssignedRoomBookingDetails(
                pRt.pHotelRequestRid > 0 ? pRt.pHotelRequestRid : null
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetAssignedHotelBookingDetailsResult> GetAssignedHotelBookingDetails(GetAssignedHotelBookingDetailsRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetAssignedHotelBookingDetails(
                pRt.pHotelRequestRid > 0 ? pRt.pHotelRequestRid : null,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetServiceCoutnerListByHotelResult> GetServiceCoutnerListByHotel(GetServiceCoutnerListByHotelRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetServiceCoutnerListByHotel(
                pRt.pHotelCodes
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetHotelRequestPriorityHotelsResult> GetHotelRequestPriorityHotels(GetHotelRequestPriorityHotelsRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetHotelRequestPriorityHotels(
                pRt.pLangCd,
                pRt.pHotelRequestRid
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetHotelRequestDtlResult> GetHotelRequestDtl(GetHotelRequestDtlRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetHotelRequestDtl(
                pRt.pHotelRequestRid,
                pRt.pCodes,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetHotelRequestDtlLstResult> GetHotelRequestDtlLst(GetHotelRequestDtlLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetHotelRequestDtlLst(
                pRt.pHotelRequestRids,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<SetHotelRequestDtlResult> SetHotelRequestDtl(SetHotelRequestDtlRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            XElement pXML = null;
            if (pRt.pLst?.Count > 0)
                pXML = XElement.Parse(Transform.ToXML(pRt.pLst).InnerXml);

            int? _errCode = 0;
            var _msg = string.Empty;

            var _lst = this.CRM_Set(_dc => _dc.SetHotelRequestDtl(
                pXML,
                Utils.ParseActionType(type),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                'N',
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;
        }

        public List<SetHotelRequestResult> SetHotelRequest(SetHotelRequestRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            #region 時間轉換
            pRt.pLst?.ForEach(item => {
                item.wStartDate = item.wStartDt.TryParse(item.wStartDate);
                item.wEndDate = item.wEndDt.TryParse(item.wEndDate);
                item.wCancelDt = item.wCancelDate.TryParse(item.wCancelDt);
            });
            #endregion

            XElement pXML = null;
            if (pRt.pLst?.Count > 0)
                pXML = XElement.Parse(Transform.ToXML(pRt.pLst).InnerXml);

            int? _errCode = 0;
            var _msg = string.Empty;

            var _lst = this.CRM_Set(_dc => _dc.SetHotelRequest(
                pXML,
                Utils.ParseActionType(type),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                'N',
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;
        }

        public List<GetAssignedRoomTaskSheetLstResult> GetAssignedRoomTaskSheetLst(GetAssignedRoomTaskSheetLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetAssignedRoomTaskSheetLst(
                pRt.bMainCompNo,
                pRt.pHotelRequestRid,
                pRt.pRelatedType,
                pRt.pStatus,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetLockServiceCounterForHotelRequestResult> GetLockServiceCounterForHotelRequest(GetLockServiceCounterForHotelRequestRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetLockServiceCounterForHotelRequest(
                pRt.pHotelRequestRid
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<SetLockServiceCounterForHotelRequestResult> SetLockServiceCounterForHotelRequest(SetLockServiceCounterForHotelRequestRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {

            XElement pXML = null;
            if (pRt.pLst?.Count > 0)
                pXML = XElement.Parse(Transform.ToXML(pRt.pLst).InnerXml);

            int? _errCode = 0;
            var _msg = string.Empty;

            var _lst = this.CRM_Set(_dc => _dc.SetLockServiceCounterForHotelRequest(
                pXML,
                Utils.ParseActionType(type),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                'N',
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;
        }
        #endregion

        #region 酒店
        public List<ActionBookingHotelResult> ActionBookingHotel(ActionBookingHotelRt pRt, ActionType pType, ref int? pErrCode, ref string pMsg, ref long? pBookingRid, ref long? pHotelBookingRid) {

            #region 時間轉換
            this.CastBookingResultDateTime(pRt.pBookingResult);

            if (pRt.pBookingHotelResult != null) {
                pRt.pBookingHotelResult.wStartDate = pRt.pBookingHotelResult.wStartDt.TryParse(pRt.pBookingHotelResult.wStartDate);
                pRt.pBookingHotelResult.wEndDate = pRt.pBookingHotelResult.wEndDt.TryParse(pRt.pBookingHotelResult.wEndDate);
            }
            #endregion

            XElement pXMLBooking = this.CastToXML(pRt.pBookingResult, "DataSet", "SetBookingResult");
            XElement pXMLBookingHotel = this.CastToXML(pRt.pBookingHotelResult, "DataSet", "Record");

            long? _bookingRid = pBookingRid;
            long? _hotelBookingRid = pHotelBookingRid;
            int? _errCode = 0;
            var _msg = string.Empty;

            var _lst = this.CRM_Set(_dc => _dc.ActionBookingHotel(
                pXMLBooking,
                pXMLBookingHotel,
                Utils.ParseActionType(pType),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                ref _bookingRid,
                ref _hotelBookingRid,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pBookingRid = _bookingRid;
            pHotelBookingRid = _hotelBookingRid;
            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;
        }

        public List<GetBookingHotelByBookingRidResult> GetBookingHotelByBookingRid(GetBookingHotelByBookingRidRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetBookingHotelByBookingRid(
                pRt.pBookingRid,
                pRt.pBookingHotelRid,
                pRt.pBookingRoomRid,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetBookingRoomByBookingHotelRidResult> GetBookingRoomByBookingHotelRid(GetBookingRoomByBookingHotelRidRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetBookingRoomByBookingHotelRid(
                pRt.pBookingHotelRid,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetHotelBookingsByRequestRidResult> GetHotelBookingsByRequestRid(GetHotelBookingsByRequestRidRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetHotelBookingsByRequestRid(
                pRt.pRequestRid
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetBookingHotelLstResult> GetBookingHotelLst(GetBookingHotelLstRt pRt, ref string pMsg) {
            #region 時間轉換
            pRt.pFromStartDate = pRt.pFromStartDt.TryParse(pRt.pFromStartDate);
            pRt.pToStartDate = pRt.pToStartDt.TryParse(pRt.pToStartDate);
            pRt.pFromEndDate = pRt.pFromEndDt.TryParse(pRt.pFromEndDate);
            pRt.pToEndDate = pRt.pToEndDt.TryParse(pRt.pToEndDate);
            #endregion

            XElement _debitCounterRidXML = null;
            if (pRt.pDebitCounterRidXML?.Count > 0)
                _debitCounterRidXML = XElement.Parse(Transform.ToXML(pRt.pDebitCounterRidXML).InnerXml);

            var _lst = this.CRM_Get(_dc => _dc.GetBookingHotelLst(
                pRt.pRefNo,
                pRt.pRegion,
                _debitCounterRidXML,
                pRt.pDebitAgentCodeIn,
                pRt.pFromStartDate,
                pRt.pToStartDate,
                pRt.pFromEndDate,
                pRt.pToEndDate,
                pRt.pBookingStatus,
                pRt.bSort,
                pRt.bPageSize,
                pRt.bPageNum,
                pRt.bLangCd
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region 房間
        public List<ActionRoomBookingDetailsResult> ActionRoomBookingDetails(ActionRoomBookingDetailsRt pRt, long pBookingRoomRid, ActionType pType, ref int? pErrCode, ref string pMsg, ref long? wBookingRid, ref long? wBookingRoomRid, ref int? wSeqNo) {
            #region 時間轉換
            this.CastBookingResultDateTime(pRt.pBookingResult);
            this.CastPassengerResultDateTime(pRt.pPassengerLst);

            if (pRt.pRoomBookingResult != null) {
                pRt.pRoomBookingResult.wStartDate = pRt.pRoomBookingResult.wStartDt.TryParse(pRt.pRoomBookingResult.wStartDate);
                pRt.pRoomBookingResult.wEndtDate = pRt.pRoomBookingResult.wEndDt.TryParse(pRt.pRoomBookingResult.wEndtDate);
            }
            #endregion

            XElement pXMLBooking = this.CastToXML(pRt.pBookingResult, "DataSet", "SetBookingResult");
            XElement pXMLBookingRoom = this.CastToXML(pRt.pRoomBookingResult, "DataSet", "Record");
            XElement pXMLPassenger = this.CastToXML(pRt.pPassengerLst, "DataSet", "SetPassengerDetailsResult");
            XElement pXMLPassengerTravelDoc = this.CastToXML(pRt.pPassengerTravelDocLst, "DataSet", "SetPassengerTravelDocResult");
            XElement pXMLHotelCheckIn = this.CastToXML(pRt.pHotelDailyCheckInLst, "DataSet", "GetHotelDailyCheckInRecordByRoombookingIdResult");

            long? _bookingRid = wBookingRid;
            long? _bookingRoomRid = wBookingRoomRid;
            int? _seqNo = wSeqNo;
            int? _errCode = 0;
            var _msg = string.Empty;

            var _lst = this.CRM_Set(_dc => _dc.ActionRoomBookingDetails(
                pXMLBooking,
                pXMLBookingRoom,
                pXMLPassenger,
                pXMLPassengerTravelDoc,
                pXMLHotelCheckIn,
                Utils.ParseActionType(pType),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                pBookingRoomRid,
                ref _bookingRid,
                ref _bookingRoomRid,
                ref _seqNo,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            wBookingRid = _bookingRid;
            wBookingRoomRid = _bookingRoomRid;
            wSeqNo = _seqNo;
            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;
        }

        public List<GetBookingRoomByBookingRidResult> GetBookingRoomByBookingRid(GetBookingRoomByBookingRidRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetBookingRoomByBookingRid(
                pRt.pBookingRid,
                pRt.pBookingRoomRid,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetBookingRoomLstResult> GetBookingRoomLst(GetBookingRoomLstRt pRt, ref string pMsg) {
            #region 時間轉換
            pRt.pFromDt = pRt.pFromDate.TryParse(pRt.pFromDt);
            pRt.pToDt = pRt.pToDate.TryParse(pRt.pToDt);
            pRt.pCheckOutDt = pRt.pCheckOutDate.TryParse(pRt.pCheckOutDt);
            #endregion

            XElement _debitCounterRidXML = null;
            if (pRt.pDebitCounterRidXML?.Count > 0)
                _debitCounterRidXML = XElement.Parse(Transform.ToXML(pRt.pDebitCounterRidXML).InnerXml);

            XElement _bookingStatusXML = null;
            if (pRt.pBookingStatusXML?.Count > 0)
                _bookingStatusXML = XElement.Parse(Transform.ToXML(pRt.pBookingStatusXML).InnerXml);

            var _lst = this.CRM_Get(_dc => _dc.GetBookingRoomLst(
                pRt.pRefNo,
                pRt.pFromDt,
                pRt.pToDt,
                pRt.pCheckOutDt,
                _debitCounterRidXML,
                pRt.pHotelRid,
                pRt.pReqAgentCodeIn,
                pRt.pDebitAgentCodeIn,
                pRt.pReqDeptCode,
                pRt.pFollowUpDeptCode,
                pRt.pAssBookerTel,
                pRt.pRoomRid,
                pRt.pOrderNo,
                pRt.pConfirmationNo,
                pRt.pRoomNo,
                pRt.pGetKeyPasscode,
                pRt.pGetKeyMethod,
                pRt.pHasStaffGetKey,
                pRt.pHasClientGetKey,
                pRt.pIsExtension,
                pRt.pIsConsigned,
                pRt.pCallCustomer,
                pRt.pQuickCollectKey,
                pRt.pIsCleaning,
                pRt.pNoteRemark,
                pRt.pWarmReminderSMS,
                pRt.pIsConnectedRoom,
                pRt.pRoomSMSSent,
                pRt.pSameFloor,
                _bookingStatusXML,
                pRt.pCounterRid,
                pRt.pTravelPkgRid,
                pRt.pRoomBookingRID,
                pRt.bSort,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);


            return _lst;
        }

        public List<GetRoomExpensesByRoomBookingIdResult> GetRoomExpensesByRoomBookingId(GetRoomExpensesByRoomBookingIdRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetRoomExpensesByRoomBookingId(
                pRt.pBookingRid,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetHotelChangeCheckInListByRoomBookingRIdResult> GetHotelChangeCheckInListByRoomBookingRid(GetHotelChangeCheckInListByRoomBookingRidRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetHotelChangeCheckInListByRoomBookingRId(
                pRt.pRoomBookingRid,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetHotelAllotmentDailyLstResult> GetHotelAllotmentDailyLst(GetHotelAllotmentDailyLstRt pRt, ref string pMsg) {
            #region 時間轉換
            pRt.pFromDate = pRt.pFromDt.TryParse(pRt.pFromDate);
            pRt.pToDate = pRt.pToDt.TryParse(pRt.pToDate);
            #endregion

            var _lst = this.CRM_Get(_dc => _dc.GetHotelAllotmentDailyLst(
                pRt.pHotelRid,
                pRt.pFromDate,
                pRt.pToDate,
                pRt.pRoomRid,
                pRt.pAllotmentGroupRid,
                pRt.pServiceCounterRid,
                pRt.pStatus,
                pRt.bPageSize,
                pRt.bPageNum,
                pRt.bLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<SetRoomAllotmentDailyRecordResult> SetRoomAllotmentDailyRecord(SetRoomAllotmentDailyRecordRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {

            XElement pXML = null;
            if (pRt.pLst?.Count > 0)
                pXML = XElement.Parse(Transform.ToXML(pRt.pLst).InnerXml);

            int? _errCode = 0;
            var _msg = string.Empty;

            var _lst = this.CRM_Set(_dc => _dc.SetRoomAllotmentDailyRecord(
                pXML,
                Utils.ParseActionType(type),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                'N',
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;
        }

        public List<GetRoomPricingDetailsByRoomIdAllotmentIdResult> GetRoomPricingDetailsByRoomIdAllotmentId(GetRoomPricingDetailsByRoomIdAllotmentIdRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetRoomPricingDetailsByRoomIdAllotmentId(
                pRt.pRoomRid,
                pRt.pAllotmentGroupId,
                pRt.pStartDate,
                pRt.pEndDate
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetHotelDailyCheckInRecordByRoombookingIdResult> GetHotelDailyCheckInRecordByRoombookingId(GetHotelDailyCheckInRecordByRoombookingIdRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetHotelDailyCheckInRecordByRoombookingId(
                pRt.pBookingRoomRid,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetRoomAllotmentNotServiceCounter_BookingResult> GetRoomAllotmentNoServiceCounter(GetRoomAllotmentNoServiceCounterRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetRoomAllotmentNotServiceCounter_Booking(
                pRt.pStatus,
                pRt.pServiceCounterRid,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum,
                pRt.pHotelRid
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetHotelRoom_BookingResult> GetHotelRoom(GetHotelRoomRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetHotelRoom_Booking(
                pRt.pStatus,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetRoomAllotment_BookingResult> GetRoomAllotment(GetRoomAllotmentRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetRoomAllotment_Booking(
                pRt.pServiceCounterRid,
                pRt.pHotelRid
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetServiceCounter_BookingResult> GetServiceCounter(GetServiceCounterRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetServiceCounter_Booking(
                pRt.pDefaultHotelCode,
                pRt.pRegion,
                pRt.pName,
                pRt.pStatus,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetRoomNoResult> CheckRoomNo(GetRoomNoRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetRoomNo(
                pRt.pFromDt,
                pRt.pToDt,
                pRt.pHotelRid,
                pRt.pRoomNo,
                pRt.pBookingRoomRid
            ), pRt, ref pMsg);

            return _lst;
        }

        public string GetRoomKeyPasscode() {
            var _pKeyPasscode = string.Empty;
            var _msg = string.Empty;

            this.DB_Invoke(crmConnectionString, _dc => _dc.GetRoomKeyPasscode(
                ref _pKeyPasscode
            ), null, ref _msg);

            return _pKeyPasscode;
        }

        public List<GetHotelDailyCheckInRecordResult> GetHotelDailyCheckInLst(GetHotelDailyCheckInRecordListRt pRt, ref string pMsg) {
            #region 時間轉換
            pRt.pRoomStartDate = pRt.pRoomStartDt.TryParse(pRt.pRoomStartDate);
            pRt.pRoomEndDate = pRt.pRoomEndDt.TryParse(pRt.pRoomEndDate);
            #endregion

            XElement _debitCounterRegionXML = null;
            if (pRt.pDebitCounterRegionXML?.Count > 0)
                _debitCounterRegionXML = XElement.Parse(Transform.ToXML(pRt.pDebitCounterRegionXML).InnerXml);

            XElement _debitCounterRidXML = null;
            if (pRt.pDebitCounterRidXML?.Count > 0)
                _debitCounterRidXML = XElement.Parse(Transform.ToXML(pRt.pDebitCounterRidXML).InnerXml);

            var _lst = this.CRM_Get(_dc => _dc.GetHotelDailyCheckInRecord(
                pRt.pHotelRid,
                pRt.pRoomRid,
                pRt.pAllotmentGroupRid,
                pRt.pRoomStartDate,
                pRt.pRoomEndDate,
                _debitCounterRegionXML,
                _debitCounterRidXML,
                pRt.pHotelRegion,
                pRt.pAgencyRoom,
                pRt.pStatus,
                pRt.bSort,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<SetHotelDailyCheckInRecordResult> SetHotelDailyCheckIn(SetHotelDailyCheckInRecordRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {

            XElement pXML = null;
            if (pRt.pLst?.Count > 0)
                pXML = XElement.Parse(Transform.ToXML(pRt.pLst).InnerXml);

            int? _errCode = pErrCode;
            var _msg = string.Empty;

            var _lst = this.CRM_Set(_dc => _dc.SetHotelDailyCheckInRecord(
                pXML,
                Utils.ParseActionType(type),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                'N',
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;
        }


        public List<GetAllotmentRoomLstForBookingResult> GetAllotmentRoomLst(GetAllotmentRoomLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetAllotmentRoomLstForBooking(
                pRt.pHotelRid,
                pRt.pAllotmentGroupRid,
                pRt.pServiceCounterRid
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region 更改入住日期
        public ActionHotelChangeCheckInResult ActionHotelChangeCheckIn(ActionHotelChangeCheckInRt pRt, ref int? pErrCode, ref string pMsg, ref long? pBookingRoomRid) {
            #region 時間轉換
            this.CastBookingResultDateTime(pRt.pBookingResult);

            pRt.pHotelChangeLst?.ForEach(item => {
                item.wOriStartDate = item.wOriStartDt.TryParse(item.wOriStartDate);
                item.wOriEndDate = item.wOriEndDt.TryParse(item.wOriEndDate);
                item.wNewStartDate = item.wNewStartDt.TryParse(item.wNewStartDate);
                item.wNewEndDate = item.wNewEndDt.TryParse(item.wNewEndDate);
            });
            #endregion

            XElement pXML = this.CastToXML(pRt, "DataSet", "ActionHotelChangeCheckInResult");
            XElement pXMLBooking = this.CastToXML(pRt.pBookingResult, "DataSet", "SetBookingResult");

            long? _bookingRoomRid = pBookingRoomRid;
            int? _errCode = 0;
            var _msg = string.Empty;

            var _lst = this.CRM_Set(_dc => _dc.ActionHotelChangeCheckIn(
                pXMLBooking,
                pXML,
                pRt.bActionType,
                pRt.bMainCompNo,
                pRt.bNonceToken,
                pRt.pIsUpdateChangeCheckIn,
                ref _bookingRoomRid,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);
            pMsg = _msg;

            return _lst?.FirstOrDefault();
        }

        public List<GetHotelChangeDateCheckInByBookingRoomIdResult> GetHotelChangeByBookingRoomRid(GetHotelChangeByBookingRoomRidRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetHotelChangeDateCheckInByBookingRoomId(
                pRt.pBookingRoomRid,
                pRt.pHotelChangeRid,
                pRt.pLangCd,
                pRt.pIsForChangeCheckIn
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetHotelCheckInLstByHotelChangeRidResult> GetHotelCheckInLstByHotelChangeRid(GetHotelCheckInLstByHotelChangeRidRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetHotelCheckInLstByHotelChangeRid(
                pRt.pHotelChangeRid,
                pRt.pRoomBookingRid,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetHotelChangeCheckInListResult> GetHotelChangeCheckInList(GetHotelChangeCheckInListRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetHotelChangeCheckInList(
                pRt.pRefNo,
                pRt.pOrderNo,
                pRt.pDebitAgentCodeIn,
                pRt.pStartDate,
                pRt.pEndDate,
                pRt.pHotelRid,
                pRt.pPaymentMethod,
                pRt.pAction,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region 乘客
        public List<ActionPassengerDetailsResult> ActionPassengerDetails(ActionPassengerDetailsRt pRt, ActionType type, long? pBookingRid, ref int? pErrCode, ref string pMsg) {

            XElement pXML = this.CastToXML(pRt, "DataSet", "ActionPassengerRt");

            int? _errCode = 0;
            var _msg = string.Empty;

            var _lst = this.CRM_Set(_dc => _dc.ActionPassengerDetails(
                pXML,
                Utils.ParseActionType(type),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                pBookingRid,
                pRt.pBookingType,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;
        }

        public List<GetPassengerByBookingRidResult> GetPassengerByBookingRid(GetPassengerByBookingRidRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetPassengerByBookingRid(
                pRt.pBookingRid,
                pRt.pType,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg); ;

            _lst?.ForEach(item => {
                item.wTakeOffDtStr = item.wTakeOffDt.ToDateTimeString();
            });

            return _lst;
        }

        public List<GetPassengerDetailsByAirTicketNoResult> GetPassengerDetailsByAirTicketNo(GetPassengerDetailsByAirTicketNoRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetPassengerDetailsByAirTicketNo(
                pRt.pStatus,
                pRt.pTicketNo,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetPassengerDetailListByType_BookingResult> GetPassengerDetailListByType(GetPassengerDetailListByTypeRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetPassengerDetailListByType_Booking(
                pRt.pType,
                pRt.pStatus,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<SetPassengerDetailsResult> SetPassengerDetails(SetPassengerDetailsRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            if (pRt.pLst?.Count > 0) {
                var _passenger = pRt.pLst.First();
                XElement pXML = this.CastToXML(_passenger, "DataSet", "SetPassengerDetailsResult");

                long? _personId = 0;
                int? _errCode = 0;
                var _msg = string.Empty;

                var _lst = this.CRM_Set(_dc => _dc.SetPassengerDetails(
                    pXML,
                    Utils.ParseActionType(type),
                    pRt.bMainCompNo,
                    pRt.bNonceToken,
                    'N',
                    _passenger.wBookingRid,
                    false,
                    ref _personId,
                    ref _errCode,
                    ref _msg
                ), pRt, ref _msg);

                pErrCode = _errCode;
                pMsg = _msg;

                return _lst;
            } else {
                return null;
            }
        }

        public List<GetPassengerTravelDocsResult> GetPassengerTravelDocs(GetPassengerTravelDocRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetPassengerTravelDocs(
                pRt.pBookingRid,
                pRt.pPassengerRid,
                pRt.pRoomBookingRid,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetPersonTravelDocListResult> GetPersonTravelDocList(GetPersonTravelDocListRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetPersonTravelDocList(
                pRt.pPersonRid,
                pRt.pPassengerRid,
                pRt.pStatus,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<SetPersonTravelDocResult> SetPersonTravelDoc(SetPersonTravelDocRt pRt, ActionType type, ref int? pErrCode, ref string pMsg) {
            XElement pXML = null;
            if (pRt.pLst?.Count > 0)
                pXML = XElement.Parse(Transform.ToXML(pRt.pLst).InnerXml);

            int? _errCode = pErrCode;
            var _msg = string.Empty;

            var _lst = this.CRM_Set(_dc => _dc.SetPersonTravelDoc(
                pXML,
                Utils.ParseActionType(type),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                'N',
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;
        }

        public List<GetDocumentByRowIDResult> GetDocumentByRowId(GetDocumentByRowIdRt pRt, ref string pMsg) {
            var _lst = this.CRMDoc_Get(_dc => _dc.GetDocumentByRowID(
                pRt.pAgentCodeIn,
                pRt.pRowID,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<SetDocumentResult> SetDocument(SetDocumentRt pRt, ref int? pErrCode, ref string pMsg) {
            XElement pXML = null;
            if (pRt.pDocumentModel?.Count > 0)
                pXML = XElement.Parse(Transform.ToXML(pRt.pDocumentModel).InnerXml);

            int? _errCode = 0;
            var _msg = string.Empty;

            var _lst = this.CRMDoc_Set(_dc => _dc.SetDocument(
                pXML,
                pRt.bActionType,
                pRt.bMainCompNo,
                new Binary(pRt.pByteFile),
                pRt.bNonceToken,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;
        }

        public List<GetPerson_BookingResult> GetPerson(GetPersonRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetPerson_Booking(
                pRt.pAgentCodeIn,
                pRt.pAgentCode,
                pRt.pCName,
                pRt.pRole,
                pRt.pStatus,
                pRt.bLangCd,
                pRt.bPageNum,
                pRt.bPageSize
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetPersonAuth_BookingResult> GetPersonAuth(GetPersonAuthRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetPersonAuth_Booking(
                pRt.pAgentCodeIn,
                pRt.pAgentCode,
                pRt.pCName,
                pRt.pRole,
                pRt.pStatus,
                pRt.bLangCd,
                pRt.bPageNum,
                pRt.bPageSize
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetCasinoByPersonResult> GetCasinoByPerson(GetCasinoByPersonRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetCasinoByPerson(
                pRt.pPersonRid
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetPriceCostAndHandlingFeeResult> GetPriceCostAndHandlingFee(GetPriceCostAndHandlingFeeRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetPriceCostAndHandlingFee(
                pRt.pRouteRid,
                pRt.pDepartureDate
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region 部門酒店訂房管理
        public List<GetDeptRoomRequestSummaryLstResult> GetDeptRoomRequestSummaryLst(GetDeptRoomRequestSummaryLstRt pRt, ref string pMsg) {
            var _token = new TokenModel { Time = pRt.pTime.TryParse(default(DateTime)), Value = pRt.pFilterXML };
            var _lst = this.Redis_Get(_token, 30, _dc => _dc.GetDeptRoomRequestSummaryLst(
                XElement.Parse(pRt.pFilterXML),
                pRt.bPageSize,
                pRt.bPageNum,
                pRt.bLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetDeptReqRoomSummaryResult> GetDeptReqRoomSummary(GetDeptReqRoomSummaryRt pRt, ref string pMsg) {
            var _token = new TokenModel { Time = pRt.pTime.TryParse(default(DateTime)), Value = pRt.pFilterXML };
            var _lst = this.Redis_Get(_token, 30, _dc => _dc.GetDeptReqRoomSummary(
                XElement.Parse(pRt.pFilterXML)
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetDeptRoomCalendarSummaryResult> GetDeptRoomCalendarSummary(GetDeptRoomCalendarSummaryRt pRt, ref string pMsg) {
            var _token = new TokenModel { Time = pRt.pTime.TryParse(default(DateTime)), Value = pRt.pFilterXML };
            var _lst = this.Redis_Get(_token, 30, _dc => _dc.GetDeptRoomCalendarSummary(
                 XElement.Parse(pRt.pFilterXML),
                 pRt.pLangCd
             ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetDeptRoomWeekCalendarSummaryResult> GetDeptRoomWeekCalendarSummary(GetDeptRoomWeekCalendarSummaryRt pRt, ref string pMsg) {
            var _token = new TokenModel { Time = pRt.pTime.TryParse(default(DateTime)), Value = pRt.pFilterXML };
            var _lst = this.Redis_Get(_token, 30, _dc => _dc.GetDeptRoomWeekCalendarSummary(
                XElement.Parse(pRt.pFilterXML),
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetDeptRoomRequestHotelLstResult> GetDeptRoomRequestHotelLst(GetDeptRoomRequestHotelLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetDeptRoomRequestHotelLst(
                pRt.pDeptCd,
                pRt.pRegionCd,
                pRt.pHotelType,
                pRt.pDate,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<SetDeptRequsetRoomResult> SetDeptRequsetRoom(SetDeptRequsetRoomRt pRt, ref int? pErrCode, ref string pMsg) {
            int? _errCode = 0;
            var _msg = string.Empty;

            XElement _xml = null;
            if (pRt.pDeptReqRoom != null)
                _xml = XElement.Parse(Transform.ToXML(new List<SetDeptRequsetRoomResult> { pRt.pDeptReqRoom }).InnerXml);

            var _lst = this.CRM_Set(_dc => _dc.SetDeptRequsetRoom(
                _xml,
                pRt.bActionType,
                pRt.bMainCompNo,
                'Y',
                0,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;

        }

        public List<SetDeptResponseRoomResult> SetDeptResponseRoom(SetDeptResponseRoomRt pRt, ref int? pErrCode, ref string pMsg) {
            int? _errCode = 0;
            var _msg = string.Empty;

            XElement _xml = null;
            if (pRt.pDeptRespRoomLst?.Count > 0)
                _xml = XElement.Parse(Transform.ToXML(pRt.pDeptRespRoomLst).InnerXml);

            var _lst = this.CRM_Set(_dc => _dc.SetDeptResponseRoom(
                _xml,
                pRt.bActionType,
                pRt.bMainCompNo,
                'Y',
                0,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;

        }

        public List<GetDeptRequestRoomLstResult> GetDeptRequestRoomLst(GetDeptRequestRoomLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetDeptRequestRoomLst(
                XElement.Parse(pRt.pFilterXML),
                pRt.bSort,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetDeptResponseRoomLstResult> GetDeptResponseRoomLst(GetDeptResponseRoomLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetDeptResponseRoomLst(
                pRt.pDeptReqRoomRid
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetRollingWinLossForDeptRoomResult> GetRollingWinLossForDeptRoom(GetRollingWinLossForDeptRoomRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetRollingWinLossForDeptRoom(
                pRt.pAgentCodeIn,
                pRt.pDeptReqRoomRid
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetAgentIdentityResult> GetAgentIdentity(GetAgentIdentityRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetAgentIdentity(
                pRt.pAgentCode
            ), pRt, ref pMsg);

            return _lst;
        }

        // Get每日房間配置計算總值
        public List<GetDeptReqRoomHotelDailyLstResult> GetDeptReqRoomHotelDailyLst(GetDeptReqRoomHotelDailyLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetDeptReqRoomHotelDailyLst(
                pRt.pRoomRid,
                pRt.pStartDate,
                pRt.pEndDate
            ), pRt, ref pMsg);

            return _lst;
        }

        // 部門酒店訂房日誌
        public List<SetDeptReqRoomLogResult> SetDeptReqRoomLog(SetDeptReqRoomLogRt pRt, ref long? pDeptReqRoomLogRid, ref int? pErrCode, ref string pMsg) {
            int? _errCode = 0;
            var _msg = string.Empty;

            XElement _xml = null;
            if (pRt.pDeptReqRoomLogLst?.Count > 0)
                _xml = XElement.Parse(Transform.ToXML(pRt.pDeptReqRoomLogLst).InnerXml);

            var _lst = this.CRM_Set(_dc => _dc.SetDeptReqRoomLog(
                _xml,
                pRt.bActionType,
                pRt.bMainCompNo,
                'Y',
                0,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;
            pDeptReqRoomLogRid = _lst?.FirstOrDefault()?.RowID ?? 0;

            return _lst;
        }

        public List<GetDeptReqRoomLogByRowIdResult> GetDeptReqRoomLogByRowId(GetDeptReqRoomLogByRowIdRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetDeptReqRoomLogByRowId(
                pRt.pRowId,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetDeptReqRoomLogLstResult> GetDeptReqRoomLogLst(GetDeptReqRoomLogLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetDeptReqRoomLogLst(
                pRt.pAgentCodeIn,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetDeptRequestRoomLstByAgentCodeResult> GetDeptRequestRoomLstByAgentCode(GetDeptRequestRoomLstByAgentCodeRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetDeptRequestRoomLstByAgentCode(
                pRt.pAgentCodeIn,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetAgentPortraitForDeptRoomResult> GetAgentPortraitForDeptRoom(GetAgentPortraitForDeptRoomRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetAgentPortraitForDeptRoom(pRt.pAgentCodeIn, pRt.pSizeType), pRt, ref pMsg);

            return _lst;
        }

        public List<GetDeptRoomActionLogByDeptRespRoomRidResult> GetDeptRoomActionLogByDeptRespRoomRid(GetDeptRoomActionLogByDeptRespRoomRidRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetDeptRoomActionLogByDeptRespRoomRid(pRt.pDeptRespRoomRid, pRt.pLangCd), pRt, ref pMsg);

            return _lst;
        }

        public GetDeptRoomOptionsResult GetDeptRoomOptions(GetDeptRoomOptionsRt pRt, ref string pMsg) {
            var pResult = default(XElement);

            this.CRM_Get(_dc => _dc.GetDeptRoomOptionLst(pRt.pLangCd, ref pResult), pRt, ref pMsg);

            var _result = default(GetDeptRoomOptionsResult);

            if (pResult != null) {
                var _serializer = new XmlSerializer(typeof(GetDeptRoomOptionsResult));
                _result = ((GetDeptRoomOptionsResult)_serializer.Deserialize(new StringReader(pResult.ToString())));
            }

            return _result;
        }

        public List<GetBookingHotelOfSunTripResult> GetBookingHotelOfSunTrip(GetBookingHotelOfSunTripRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetBookingHotelOfSunTrip(), pRt, ref pMsg);

            return _lst;
        }

        public List<SetDeptRequsetRoomTestModeResult> SetDeptRequsetRoomTestMode(SetDeptRequsetRoomTestModeRt pRt, ref int? pErrCode, ref string pMsg) {
            int? _errCode = 0;
            var _msg = string.Empty;

            var _lst = this.CRM_Set(_dc => _dc.SetDeptRequsetRoomTestMode(
                null,
                pRt.pRequestDept,
                pRt.pUpdBy,
                pRt.bMainCompNo,
                0,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;
        }

        public List<GetDeptReqRoomFollowSummaryResult> GetDeptReqRoomFollowSummary(GetDeptReqRoomFollowSummaryRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetDeptReqRoomFollowSummary(
                pRt.pUserRID,
                pRt.pDeptCd,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<SetDeptRoomFollowQueryResult> SetDeptRoomFollowQuery(SetDeptRoomFollowQueryRt pRt, ref int? pErrCode, ref string pMsg) {
            int? _errCode = 0;
            var _msg = string.Empty;

            var _lst = this.CRM_Set(_dc => _dc.SetDeptRoomFollowQuery(
                pRt.pUserRID,
                pRt.pUpdBy,
                pRt.pFollowUser?.Length > 0 ? string.Join(",", pRt.pFollowUser) : string.Empty,
                pRt.bMainCompNo,
                'Y',
                0,
                ref _errCode,
                ref _msg
            ), pRt, ref pMsg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;
        }

        public List<GetDeptRoomFollowQueryResult> GetDeptRoomFollowQuery(GetDeptRoomFollowQueryRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetDeptRoomFollowQuery(
                pRt.pUserRID,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region Cash Transfer
        public List<ActionCashTransferResult> ActionCashTransfer(ActionCashTransferRt pRt, ref long? pCashTransferRid, ref string pTransferGUID, ref int? pErrCode, ref string pMsg) {
            XElement pXMLCashTransfer = this.CastToXML(pRt.pCashTransferResult, "DataSet", "Record");
            XElement pXMLCashTransferDtl = this.CastToXML(pRt.pCashTransferDtlLst, "DataSet", "Record");
            XElement pXMLTransferCentre = XElement.Parse(AcsUtils.TransferCentre_ToXML(pRt.pTransferModel).InnerXml);

            long? _cashTransferRid = pCashTransferRid;
            int? _errCode = 0;
            var _msg = string.Empty;

            var _lst = this.CRM_Set(_dc => _dc.ActionCashTransfer(
                pXMLCashTransfer,
                pXMLCashTransferDtl,
                pXMLTransferCentre,
                pRt.bMainCompNo,
                pRt.bMainCageCodeIn,
                pRt.bMainCounter,
                pRt.pCompNo,
                pRt.bCageCodeIn,
                pRt.pAuthBy,
                pRt.pType,
                pRt.pRemark,
                pRt.bNonceToken,
                ref _cashTransferRid,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pCashTransferRid = _cashTransferRid;
            pTransferGUID = _lst?.FirstOrDefault()?.wTransferGUID;
            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;
        }

        public List<SetCashTransferResult> SetCashTransfer(SetCashTransferRt pRt, ref int? pErrCode, ref string pMsg) {
            XElement _xml = null;
            if (pRt.pLst?.Count > 0)
                _xml = XElement.Parse(Transform.ToXML(pRt.pLst).InnerXml);

            long? _cashTransferRid = 0;
            int? _errCode = 0;
            var _msg = string.Empty;

            var _lst = this.CRM_Set(_dc => _dc.SetCashTransfer(
                _xml,
                null,
                pRt.bMainCompNo,
                pRt.bMainCageCodeIn,
                pRt.bMainCounter,
                pRt.pCompNo,
                pRt.bCageCodeIn,
                pRt.pAuthBy,
                pRt.pType,
                pRt.pRemark,
                0,
                pRt.bNonceToken,
                'Y',
                ref _cashTransferRid,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pMsg = _msg;
            return _lst;
        }

        public List<GetCashTransferResult> GetCashTransfer(GetCashTransferRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetCashTransfer(
                pRt.pRowID,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetCashTransferDtlResult> GetCashTransferDtl(GetCashTransferDtlRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetCashTransferDtl(
                pRt.pRowID
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetCashTransferLstResult> GetCashTransferLst(GetCashTransferLstRt pRt, ref string pMsg) {

            pRt.pTranDt = pRt.pTranDate.TryParse(pRt.pTranDt);
            XElement _counterRidXML = null;
            if (pRt.pCounterRidXML?.Count > 0)
                _counterRidXML = XElement.Parse(Transform.ToXML(pRt.pCounterRidXML).InnerXml);

            var _lst = this.CRM_Get(_dc => _dc.GetCashTransferLst(
                pRt.pRefNo,
                pRt.pInAgentCodeIn,
                pRt.pCashTransferStatus,
                pRt.pTranDt,
                _counterRidXML,
                pRt.bLangCd,
                pRt.bPageNum,
                pRt.bPageSize
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetCashTransferDtlLstResult> GetCashTransferDtlLst(GetCashTransferDtlLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetCashTransferDtlLst(
                pRt.pCashTransferRid,
                pRt.pBookingRid,
                pRt.pStatus,
                pRt.bLangCd,
                pRt.bPageNum,
                pRt.bPageSize
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<SetCashTransferDtlResult> SetCashTransferDtl(SetCashTransferDtlRt pRt, ref int? pErrCode, ref string pMsg) {
            XElement _xml = null;
            if (pRt.pLst?.Count > 0)
                _xml = XElement.Parse(Transform.ToXML(pRt.pLst).InnerXml);

            long? _cashTransferRid = pRt.pCashTransferRid;
            int? _errCode = 0;
            var _msg = string.Empty;

            var _lst = this.CRM_Set(_dc => _dc.SetCashTransferDtl(
                _xml,
                pRt.bMainCompNo,
                0, pRt.bNonceToken,
                'Y',
                ref _cashTransferRid,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg).ToList();

            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;
        }

        public List<GetBookingByCashTransferResult> GetBookingByCashTransfer(GetBookingByCashTransferRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetBookingByCashTransfer(
                pRt.pCrtDt,
                pRt.pDebitAgentCodeIn,
                pRt.bLangCd,
                pRt.bPageNum,
                pRt.bPageSize
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetCashTransferCageDtlResult> GetCashTransferCageDtl(GetCashTransferCageDtlRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetCashTransferCageDtl(
                pRt.pCashTranRid
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetCashTransferInAgentLstResult> GetCashTransferInAgentLst(ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetCashTransferInAgentLst(), null, ref pMsg);

            return _lst;
        }

        public List<GetCashTransferLst_UserControlResult> GetCashTransferLst_UserControl(GetCashTransferLst_UserControlRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetCashTransferLst_UserControl(
                pRt.pBookingRid,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetAgentChipsByCage_CRMResult> GetAgentChipsByCage_CRM(GetAgentChipsByCage_CRMRt pRt, ref int? pErrCode, ref string pMsg) {
            int? _errCode = 0;
            var _msg = string.Empty;

            var _lst = this.CRM_Get(_dc => _dc.GetAgentChipsByCage_CRM(
                pRt.pAgentCodeIn,
                pRt.pLocationGrp,
                pRt.pCurrCode,
                pRt.pUserRid.ToString(),
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;
        }

        public List<GetCashTransferByBookingResult> GetCashTransferByBooking(GetCashTransferByBookingRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetCashTransferByBooking(
                pRt.pOutAgentCodeIn,
                pRt.pCrtDt,
                pRt.bLangCd,
                pRt.bPageNum,
                pRt.bPageSize
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetAgentHoldAmount_ByCurrCode_CRMResult> GetAgentHoldAmount_ByCurrCode_CRM(GetAgentHoldAmount_ByCurrCode_CRMRt pRt, ref int? pErrCode, ref string pMsg) {
            int? _errCode = 0;
            var _msg = string.Empty;

            var _lst = this.CRM_Get(_dc => _dc.GetAgentHoldAmount_ByCurrCode_CRM(
                pRt.pAgentCodeIn,
                pRt.pCurrCode,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;
        }

        public string GetCashTransferRefNo() {
            var _pRefNo = string.Empty;
            var _msg = string.Empty;

            this.DB_Invoke(crmConnectionString, _dc => _dc.GetCashTransferRefNo(
                ref _pRefNo
            ), null, ref _msg);

            return _pRefNo;
        }
        #endregion

        public List<GetTravelAgencyInvoiceResult> GetTravelAgencyInvoice(GetTravelAgencyInvoiceRt pRt, ref string pMsg) {
            #region 時間轉換
            pRt.pStartDateFrom = pRt.pStartDate.TryParse(pRt.pStartDateFrom);
            pRt.pEndDateFrom = pRt.pEndDate.TryParse(pRt.pEndDateFrom);
            #endregion

            var _lst = this.CRM_Get(_dc => _dc.GetTravelAgencyInvoice(
                pRt.pAgentCodeIn,
                pRt.pStatus,
                pRt.pHotelRid,
                pRt.pTravelAgencyInvoiceRefNo,
                pRt.pHotelBookingRid,
                pRt.pTravelAgencyInvoiceRid,
                pRt.pStartDateFrom,
                pRt.pEndDateFrom,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<SetTravelAgencyInvoiceResult> SetTravelAgencyInvoice(SetTravelAgencyInvoiceRt pRt, ActionType type, ref long? pTravelAgencyRid, ref int? pErrCode, ref string pMsg) {
            #region 時間轉換
            pRt.pLst?.ForEach(item => {
                item.wStartDate = item.wStartDt.TryParse(item.wStartDate);
                item.wEndDate = item.wEndDt.TryParse(item.wEndDate);
            });
            #endregion

            XElement pXML = null;
            if (pRt.pLst?.Count > 0)
                pXML = XElement.Parse(Transform.ToXML(pRt.pLst).InnerXml);

            long? _travelAgencyRid = pTravelAgencyRid;
            int? _errCode = 0;
            var _msg = string.Empty;

            var _lst = this.CRM_Set(_dc => _dc.SetTravelAgencyInvoice(
                pXML,
                Utils.ParseActionType(type),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                'N',
                ref _travelAgencyRid,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pMsg = _msg;
            pErrCode = _errCode;
            pTravelAgencyRid = _travelAgencyRid;

            return _lst;
        }

        public List<GetTravelAgencyList_BookingResult> GetTravelAgencyList(GetTravelAgencyListRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetTravelAgencyList_Booking(
                pRt.pCode,
                pRt.pName,
                pRt.pStatus
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetAirportListForBookingResult> GetAirportListForBooking(GetAirportListForBookingRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetAirportListForBooking(
                pRt.pName,
                pRt.pCode,
                pRt.pCity
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetHotelListResult> GetHotelList(GetHotelListRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetHotelList(
                pRt.pOnlyBaseHotel,
                pRt.pBookingRid
            ), pRt, ref pMsg);

            return _lst;
        }

        //退存卡
        #region Cash Transfer Refund
        public List<GetCashTransferRefundLstResult> GetCashTransferRefundLst(GetCashTransferRefundLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetCashTransferRefundLst(
                pRt.pRefNo,
                pRt.pInAgentCodeIn,
                pRt.pOutAgentCodeIn,
                pRt.pCrtFmDate,
                pRt.pCrtToDate,
                pRt.pCashTransferRefNo,
                pRt.pTransferFmDate,
                pRt.pTransferToDate,
                pRt.pStatus,
                pRt.bPageNum,
                pRt.bPageSize
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetCashTransferRefund_RefNoResult> GetCashTransferRefund_RefNo(GetCashTransferRefund_RefNoRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetCashTransferRefund_RefNo(
                pRt.pRefNo
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<SetCashTransferRefundResult> SetCashTransferRefund(SetCashTransferRefundRt pRt, ref int? pErrCode, ref string pMsg) {
            XElement _xml = null;
            if (pRt.pLst?.Count > 0)
                _xml = XElement.Parse(Transform.ToXML(pRt.pLst).InnerXml);

            long? _cashTransferRid = 0;
            int? _errCode = 0;
            var _msg = string.Empty;

            var _lst = this.CRM_Set(_dc => _dc.SetCashTransferRefund(
                _xml,
                pRt.bMainCompNo,
                'Y',
                pRt.bNonceToken,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pMsg = _msg;
            return _lst;
        }

        public List<SetCashTransferRefundExchangeResult> SetCashTransferRefundExchange(SetCashTransferRefundExchangeRt pRt, ref int? pErrCode, ref string pMsg) {
            int? _errCode = 0;
            var _msg = string.Empty;

            var _lst = this.CRM_Set(_dc => _dc.SetCashTransferRefundExchange(
               pRt.pRowID,
               pRt.bMainCompNo,
               pRt.bMainCageCodeIn,
               pRt.pCompNo,
               pRt.bCageCodeIn,
               'Y',
               pRt.bNonceToken,
               pRt.pUpdBy,
               ref _errCode,
                ref _msg
                ), pRt, ref _msg);

            pMsg = _msg;
            return _lst;
        }

        public List<SetProcessCashTransferRefundResult> SetProcessCashTransferRefund(SetProcessCashTransferRefundRt pRt, ref int? pErrCode, ref string pMsg) {
            XElement _xml = null;
            if (pRt.pLst?.Count > 0)
                _xml = XElement.Parse(Transform.ToXML(pRt.pLst).InnerXml);

            long? _cashTransferRid = 0;
            int? _errCode = 0;
            var _msg = string.Empty;

            var _lst = this.CRM_Set(_dc => _dc.SetProcessCashTransferRefund(
                _xml,
                pRt.bMainCompNo,
                'Y',
                pRt.bNonceToken,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pMsg = _msg;
            return _lst;
        }
        #endregion

        //2024-07-03 Osborn add, OP#1306
        #region 高爾夫
        public List<ActionBookingGolfCourseResult> ActionBookingGolfCourse(ActionBookingGolfCourseRt pRt, ActionType pType, ref int? pErrCode, ref string pMsg, ref long? pBookingRid, ref long? pGolfBookingRid) {

            #region 時間轉換
            this.CastBookingResultDateTime(pRt.pBookingResult);

            if (pRt.pBookingGolfCourseResult != null) {
                pRt.pBookingGolfCourseResult.wApplyDate = pRt.pBookingGolfCourseResult.wApplyDt.TryParse(pRt.pBookingGolfCourseResult.wApplyDate);
                pRt.pBookingGolfCourseResult.wTeeOffDate = pRt.pBookingGolfCourseResult.wTeeOffDt.TryParse(pRt.pBookingGolfCourseResult.wTeeOffDate);
            }
            #endregion

            XElement pXMLBooking = this.CastToXML(pRt.pBookingResult, "DataSet", "SetBookingResult");
            XElement pXMLBookingGolf = this.CastToXML(pRt.pBookingGolfCourseResult, "DataSet", "Record");
            XElement pXMLPassengerDetail = this.CastToXML(pRt.pPassengerLst, "DataSet", "SetPassengerDetailsResult");
            XElement pXMLPassengerTravelDoc = this.CastToXML(pRt.pPassengerTravelDocLst, "DataSet", "SetPassengerTravelDocResult");

            long? _bookingRid = pBookingRid;
            long? _golfBookingRid = pGolfBookingRid;
            int? _errCode = 0;
            var _msg = string.Empty;

            var _lst = this.CRM_Set(_dc => _dc.ActionBookingGolfCourse(
                pXMLBooking,
                pXMLBookingGolf,
                pXMLPassengerDetail,
                pXMLPassengerTravelDoc,
                null,
                Utils.ParseActionType(pType),
                pRt.bMainCompNo,
                pRt.bNonceToken,
                ref _bookingRid,
                ref _golfBookingRid,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pBookingRid = _bookingRid;
            pGolfBookingRid = _golfBookingRid;
            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;
        }
        public List<GetBookingGolfCourseLstResult> GetBookingGolfCourseLst(GetBookingGolfCourseLstRt pRt, ref string pMsg) {
            #region 時間轉換
            pRt.pFromDebitDt = pRt.pFromDebitDate.TryParse(pRt.pFromDebitDt);
            pRt.pToDebitDt = pRt.pToDebitDate.TryParse(pRt.pToDebitDt);
            pRt.pFromApplyDt = pRt.pFromApplyDate.TryParse(pRt.pFromApplyDt);
            pRt.pToApplyDt = pRt.pToApplyDate.TryParse(pRt.pToApplyDt);
            #endregion

            XElement _debitCounterRidXML = null;
            if (pRt.pDebitCounterRidXML?.Count > 0)
                _debitCounterRidXML = XElement.Parse(Transform.ToXML(pRt.pDebitCounterRidXML).InnerXml);

            XElement _bookingStatusXML = null;
            if (pRt.pBookingStatusXML?.Count > 0)
                _bookingStatusXML = XElement.Parse(Transform.ToXML(pRt.pBookingStatusXML).InnerXml);
            var _lst = this.CRM_Get(_dc => _dc.GetBookingGolfCourseLst(
                pRt.pRefNo,
                pRt.pFromDebitDt,
                pRt.pToDebitDt,
                _debitCounterRidXML,
                pRt.pReqDeptCode,
                pRt.pFollowUpDeptCode,
                pRt.pDebitAgentCodeIn,
                pRt.pReqAgentCodeIn,
                pRt.pTravelAgencyRid,
                pRt.pOrderNo,
                pRt.pGolfCourse,
                pRt.pFromApplyDt,
                pRt.pToApplyDt,
                pRt.pGolfExpType,
                pRt.pPaymentMethod,
                _bookingStatusXML,
                pRt.bSort,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }
        public List<GetBookingGolfCourseResult> GetBookingGolfCourseByRequestRid(GetBookingGolfCourseRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetBookingGolfCourse(
                pRt.pRequestRid
            ), pRt, ref pMsg);

            return _lst;
        }
        public List<GetBookingGolfCourseByBookingRidResult> GetBookingGolfCourseByBookingRid(GetBookingGolfCourseByBookingRidRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetBookingGolfCourseByBookingRid(
                pRt.pBookingRid,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion
        #region Private XML Method
        private XElement CastToXML<T>(T pResult, string pRootName, string pNodeName) where T : class {
            XElement _xml = null;

            if (pResult != null) {
                var _doc = new XmlDocument();
                var _node = _doc.CreateElement(pRootName);
                _doc.AppendChild(_node);

                Set_SubAttribute(pResult, pNodeName, _doc, _node);

                _xml = XElement.Parse(_doc.InnerXml);
            }

            return _xml;
        }

        private XElement CastToXML<T>(List<T> pResultLst, string pRootName, string pNodeName) where T : class {
            XElement _xml = null;

            if (pResultLst?.Count > 0) {
                var _doc = new XmlDocument();
                var _node = _doc.CreateElement(pRootName);
                _doc.AppendChild(_node);

                Set_SubAttribute(pResultLst, pNodeName, _doc, _node);

                _xml = XElement.Parse(_doc.InnerXml);
            }

            return _xml;
        }

        private void Set_SubAttribute<T>(T _rec, string pElementName, XmlDocument _xdoc, XmlNode _rootNode) where T : class {
            T _t = (T)Activator.CreateInstance(typeof(T));
            var _tp = from ps in _t.GetType().GetProperties()
                      where ps.CanWrite
                      select ps;
            XmlNode _recNode = _xdoc.CreateElement(pElementName);
            foreach (var _fld in _tp) {
                if (_fld.GetValue(_rec, null) != null) {
                    // Model in TransferModel
                    if (_fld.GetValue(_rec, null) is SetBookingResult) {
                        Set_SubAttribute((SetBookingResult)_fld.GetValue(_rec, null), "SetBookingResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is GetBookingCheckInServiceResult) {
                        Set_SubAttribute((GetBookingCheckInServiceResult)_fld.GetValue(_rec, null), "Record", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is GetBookingLeadingResult) {
                        Set_SubAttribute((GetBookingLeadingResult)_fld.GetValue(_rec, null), "GetBookingLeadingResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is GetPassengerDetailsResult) {
                        Set_SubAttribute((GetPassengerDetailsResult)_fld.GetValue(_rec, null), "SetPassengerDetailsResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<GetPassengerDetailsResult>) {
                        Set_SubAttribute((List<GetPassengerDetailsResult>)_fld.GetValue(_rec, null), "SetPassengerDetailsResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is SetPassengerTravelDocResult) {
                        Set_SubAttribute((SetPassengerTravelDocResult)_fld.GetValue(_rec, null), "SetPassengerTravelDocResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<SetPassengerTravelDocResult>) {
                        Set_SubAttribute((List<SetPassengerTravelDocResult>)_fld.GetValue(_rec, null), "SetPassengerTravelDocResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is SetTicketCollectionResult) {
                        Set_SubAttribute((SetTicketCollectionResult)_fld.GetValue(_rec, null), "SetTicketCollectionResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<SeteVoucherResult>) {
                        Set_SubAttribute((List<SeteVoucherResult>)_fld.GetValue(_rec, null), "SeteVoucherResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is GetBookingAirTicketResult) {
                        Set_SubAttribute((GetBookingAirTicketResult)_fld.GetValue(_rec, null), "GetBookingAirTicketResult", _xdoc, _rootNode);
                    }
                    //else if (_fld.GetValue(_rec, null) is List<AdditionalExpensesResult>) {
                    //    Set_SubAttribute((List<AdditionalExpensesResult>)_fld.GetValue(_rec, null), "AdditionalExpensesResult", _xdoc, _rootNode);
                    //} 
                    else if (_fld.GetValue(_rec, null) is List<GetAirTicketRouteLstResult>) {
                        Set_SubAttribute((List<GetAirTicketRouteLstResult>)_fld.GetValue(_rec, null), "GetAirTicketRouteLstResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is GetBookingShowResult) {
                        Set_SubAttribute((GetBookingShowResult)_fld.GetValue(_rec, null), "SetShowTicketBookingResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is SetAdditionalExpensesResult) {
                        Set_SubAttribute((SetAdditionalExpensesResult)_fld.GetValue(_rec, null), "SetAdditionalExpensesResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<GetBookingShowResult>) {
                        Set_SubAttribute((List<GetBookingShowResult>)_fld.GetValue(_rec, null), "Record", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is GetBookingPickUpResult) {
                        Set_SubAttribute((GetBookingPickUpResult)_fld.GetValue(_rec, null), "GetBookingPickUpResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is GetBookingTourGuideResult) {
                        Set_SubAttribute((GetBookingTourGuideResult)_fld.GetValue(_rec, null), "GetBookingTourGuideResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is GetBookingFerryByBookingRidResult) {
                        Set_SubAttribute((GetBookingFerryByBookingRidResult)_fld.GetValue(_rec, null), "Record", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<SetAllotmentTicketResult>) {
                        Set_SubAttribute((List<SetAllotmentTicketResult>)_fld.GetValue(_rec, null), "SetAllotmentTicketResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is GetBookingHeliByBookingRidResult) {
                        Set_SubAttribute((GetBookingHeliByBookingRidResult)_fld.GetValue(_rec, null), "Record", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is GetBookingRestaurantResult) {
                        Set_SubAttribute((GetBookingRestaurantResult)_fld.GetValue(_rec, null), "Record", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is GetBookingTravelPackageResult) {
                        Set_SubAttribute((GetBookingTravelPackageResult)_fld.GetValue(_rec, null), "Record", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is GetAdditionalExpenseResult) {
                        Set_SubAttribute((GetAdditionalExpenseResult)_fld.GetValue(_rec, null), "Record", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is GetBookingVisaResult) {
                        Set_SubAttribute((GetBookingVisaResult)_fld.GetValue(_rec, null), "Record", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is SetVisaCollectionResult) {
                        Set_SubAttribute((SetVisaCollectionResult)_fld.GetValue(_rec, null), "SetVisaCollectionResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is GetBookingPrivatePlaneResult) {
                        Set_SubAttribute((GetBookingPrivatePlaneResult)_fld.GetValue(_rec, null), "SetBookingPrivatePlaneResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is SetHotelBookingRequestResult) {
                        Set_SubAttribute((SetHotelBookingRequestResult)_fld.GetValue(_rec, null), "SetHotelBookingRequestResult", _xdoc, _rootNode);
                    }
                    //else if (_fld.GetValue(_rec, null) is SetRoomBookingDetailsResult) {
                    //    Set_SubAttribute((SetRoomBookingDetailsResult)_fld.GetValue(_rec, null), "SetRoomBookingDetailsResult", _xdoc, _rootNode);
                    //} 
                    else if (_fld.GetValue(_rec, null) is List<SetHotelBookingRequestDtlResult>) {
                        Set_SubAttribute((List<SetHotelBookingRequestDtlResult>)_fld.GetValue(_rec, null), "SetHotelBookingRequestDtlResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<GetBookingHotelResult>) {
                        Set_SubAttribute((List<GetBookingHotelResult>)_fld.GetValue(_rec, null), "GetBookingHotelResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is GetBookingHotelResult) {
                        Set_SubAttribute((GetBookingHotelResult)_fld.GetValue(_rec, null), "GetBookingHotelResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<GetHotelDailyCheckInRecordByRoombookingIdResult>) {
                        Set_SubAttribute((List<GetHotelDailyCheckInRecordByRoombookingIdResult>)_fld.GetValue(_rec, null), "GetHotelDailyCheckInRecordByRoombookingIdResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<GetHotelChangeDateCheckInByBookingRoomIdResult>) {
                        Set_SubAttribute((List<GetHotelChangeDateCheckInByBookingRoomIdResult>)_fld.GetValue(_rec, null), "GetHotelChangeDateCheckInByBookingRoomIdResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<SetPrivatePlaneRouteDtlResult>) {
                        Set_SubAttribute((List<SetPrivatePlaneRouteDtlResult>)_fld.GetValue(_rec, null), "SetPrivatePlaneRouteDtlResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<RequestModels.Booking.ActionBookingShowTicketRt>) {
                        Set_SubAttribute((List<RequestModels.Booking.ActionBookingShowTicketRt>)_fld.GetValue(_rec, null), "ActionBookingShowTicketResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<GetShowTicketPriceByBookingShowIdResult>) {
                        Set_SubAttribute((List<GetShowTicketPriceByBookingShowIdResult>)_fld.GetValue(_rec, null), "GetShowTicketPriceByBookingShowIdResult", _xdoc, _rootNode);
                    } else if (_fld.GetValue(_rec, null) is List<GetHotelChangeResult>) {
                        Set_SubAttribute((List<GetHotelChangeResult>)_fld.GetValue(_rec, null), "Record", _xdoc, _rootNode);
                    } else
                        _recNode.Attributes.Append(Get_Attribute(_xdoc, _rec, _fld));
                }
            }
            _rootNode.AppendChild(_recNode);
        }

        private void Set_SubAttribute<T>(List<T> pList, string pElementName, XmlDocument _xdoc, XmlNode _rootNode) where T : class {
            T _t = (T)Activator.CreateInstance(typeof(T));
            var _tp = from ps in _t.GetType().GetProperties()
                      where ps.CanWrite
                      select ps;

            foreach (var _rec in pList) {
                XmlNode _recNode = _xdoc.CreateElement(pElementName);
                foreach (var _fld in _tp) {
                    if (_fld.GetValue(_rec, null) != null) {
                        if (_fld.GetValue(_rec, null) is SeteVoucherResult) {
                            Set_SubAttribute((SeteVoucherResult)_fld.GetValue(_rec, null), "SeteVoucherResult", _xdoc, _rootNode);
                        } else if (_fld.GetValue(_rec, null) is SetTicketCollectionResult) {
                            Set_SubAttribute((SetTicketCollectionResult)_fld.GetValue(_rec, null), "SetTicketCollectionResult", _xdoc, _rootNode);
                            //} else if (_fld.GetValue(_rec, null) is SetClientDetailsResult) {
                            //    Set_SubAttribute((SetClientDetailsResult)_fld.GetValue(_rec, null), "SetClientDetailsResult", _xdoc, _rootNode);                      
                        } else if (_fld.GetValue(_rec, null) is List<SetAdditionalExpensesResult>) {
                            Set_SubAttribute((List<SetAdditionalExpensesResult>)_fld.GetValue(_rec, null), "SetAdditionalExpensesResult", _xdoc, _rootNode);
                        } else if (_fld.GetValue(_rec, null) is SetAdditionalExpensesResult) {
                            Set_SubAttribute((SetAdditionalExpensesResult)_fld.GetValue(_rec, null), "SetAdditionalExpensesResult", _xdoc, _rootNode);
                        } else if (_fld.GetValue(_rec, null) is GetPassengerDetailsResult) {
                            Set_SubAttribute((GetPassengerDetailsResult)_fld.GetValue(_rec, null), "SetPassengerDetailsResult", _xdoc, _rootNode);
                        } else if (_fld.GetValue(_rec, null) is SetBookingResult) {
                            Set_SubAttribute((SetBookingResult)_fld.GetValue(_rec, null), "SetAdditionalExpBookingResult", _xdoc, _rootNode);
                        } else if (_fld.GetValue(_rec, null) is List<SeteVoucherResult>) {
                            Set_SubAttribute((List<SeteVoucherResult>)_fld.GetValue(_rec, null), "SetAdditionalExpVoucherResult", _xdoc, _rootNode);
                        } else if (_fld.GetValue(_rec, null) is List<SetPassengerTravelDocResult>) {
                            Set_SubAttribute((List<SetPassengerTravelDocResult>)_fld.GetValue(_rec, null), "SetPassengerTravelDocResult", _xdoc, _rootNode);
                        } else if (_fld.GetValue(_rec, null) is GetBookingTourGuideResult) {
                            Set_SubAttribute((GetBookingTourGuideResult)_fld.GetValue(_rec, null), "GetBookingTourGuideResult", _xdoc, _rootNode);
                        } else if (_fld.GetValue(_rec, null) is SetVisaCollectionResult) {
                            Set_SubAttribute((SetVisaCollectionResult)_fld.GetValue(_rec, null), "SetVisaCollectionResult", _xdoc, _rootNode);
                        } else if (_fld.GetValue(_rec, null) is GetAirTicketRouteLstResult) {
                            Set_SubAttribute((GetAirTicketRouteLstResult)_fld.GetValue(_rec, null), "GetAirTicketRouteLstResult", _xdoc, _rootNode);
                        } else if (_fld.GetValue(_rec, null) is List<GetAirTicketRouteLstResult>) {
                            Set_SubAttribute((List<GetAirTicketRouteLstResult>)_fld.GetValue(_rec, null), "GetAirTicketRouteLstResult", _xdoc, _rootNode);
                        } else {
                            _recNode.Attributes.Append(Get_Attribute(_xdoc, _rec, _fld));
                        }

                    }
                }
                _rootNode.AppendChild(_recNode);
            }
        }

        private XmlAttribute Get_Attribute(XmlDocument _xdoc, object _rec, System.Reflection.PropertyInfo _fld) {
            XmlAttribute _attribute = _xdoc.CreateAttribute(_fld.Name);
            if (_fld.GetValue(_rec, null) is DateTime)
                _attribute.Value = ((DateTime)_fld.GetValue(_rec, null)).ToString(ConstantString.STR_DATETIME_LONG);
            else if (_fld.GetValue(_rec, null) is byte[])
                _attribute.Value = (_fld.GetValue(_rec, null) as byte[] == null) ? null : Convert.ToBase64String(_fld.GetValue(_rec, null) as Byte[]);
            else if (_fld.GetValue(_rec, null) is char)
                _attribute.Value = Regex.IsMatch(_fld.GetValue(_rec, null).ToString(), "[0-9A-Za-z]") ? _fld.GetValue(_rec, null).ToString() : null;
            else
                _attribute.Value = _fld.GetValue(_rec, null).ToString();

            return _attribute;
        }
        #endregion
    }
}
