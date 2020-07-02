using AcsFabric.Data.Helper;
using CRM.Data.DataContext.InventoryDataContext;
using CRM.Data.Helpers;
using CRM.Data.RequestModels.Inventory;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Data.Linq;
using System.Linq;
using System.Runtime.CompilerServices;
using System.Transactions;
using System.Xml.Linq;

namespace CRM.Data.Infos.Inventory {
    public class InventoryInfo {
        private string crmConnectionString = CRM.Data.Properties.Settings.Default.CRMConnectionString;
        private int _TransactionScopeTimeOut = 60;

        #region Invoker
        private TResult DB_Invoke<TResult>(string pConnectionString, Func<InventoryDataContext, TResult> pMethod, BaseRt pRt, ref string pMsg, [CallerMemberName] string pCallerMemberName = default(string)) {
            var _result = default(TResult);
            try {
                using (var _dc = new InventoryDataContext(pConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _result = pMethod.Invoke(_dc);

                    pMsg = string.IsNullOrWhiteSpace(pMsg) ? "OK" : pMsg;
                }
            } catch (Exception e) {
                pMsg = e.Message;
                _result = default(TResult);
                AcsUtils.WriteEvtLog($"InventoryInfo.{pCallerMemberName}", e);
            }

            return _result;
        }

        private List<TResult> CRM_Set<TResult>(Func<InventoryDataContext, ISingleResult<TResult>> pMethod, BaseRt pRt, ref string pMsg, [CallerMemberName] string pCallerMemberName = default(string)) {
            return this.DB_Invoke(crmConnectionString, _dc => pMethod.Invoke(_dc)?.ToList(), pRt, ref pMsg, pCallerMemberName);
        }

        private List<TResult> CRM_Get<TResult>(Func<InventoryDataContext, ISingleResult<TResult>> pMethod, BaseRt pRt, ref string pMsg, [CallerMemberName] string pCallerMemberName = default(string)) {
            return this.DB_Invoke(crmConnectionString, _dc => pMethod.Invoke(_dc)?.ToList(), pRt, ref pMsg, pCallerMemberName);
        }
        #endregion

        #region Item Category
        public List<SetItemCategoryResult> SetItemCategory(SetItemCategoryRt pRt, ref int? pErrCode, ref string pMsg) {
            var pXML = XElement.Parse(Transform.ToXML(pRt.pLst).InnerXml);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetItemCategory(
                pXML,
                pRt.bMainCompNo,
                0,
                pRt.bNonceToken,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetItemCategoryResult> GetItemCategory(GetItemCategoryRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetItemCategory(pRt.pRowID), pRt, ref pMsg);

            return _lst;
        }

        public List<GetItemCategoryLstResult> GetItemCategoryLst(GetItemCategoryLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetItemCategoryLst(
                pRt.pName,
                pRt.pStatus,
                pRt.pPageNum,
                pRt.pPageSize
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region Item
        public List<SetItemResult> SetItem(SetItemRt pRt, ref int? pErrCode, ref string pMsg) {
            var pXML = XElement.Parse(Transform.ToXML(pRt.pLst).InnerXml);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetItem(
                pXML,
                pRt.bMainCompNo,
                0,
                pRt.bNonceToken,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetItemResult> GetItem(GetItemRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetItem(pRt.pRowID), pRt, ref pMsg);

            return _lst;
        }

        public List<GetItemLstResult> GetItemLst(GetItemLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetItemLst(
                pRt.pName,
                pRt.pCategoryRid,
                pRt.pBarcode,
                pRt.pIsSerialItem,
                pRt.pStatus,
                pRt.pPageNum,
                pRt.pPageSize
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetItemByKeyResult> GetItemByKey(GetItemByKeyRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetItemByKey(
                pRt.pBarcode,
                pRt.pSerialNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<SetItemSerialResult> SetItemSerial(SetItemSerialRt pRt, ref int? pErrCode, ref string pMsg) {
            var pXML = XElement.Parse(Transform.ToXML(pRt.pLst).InnerXml);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetItemSerial(
                pXML,
                pRt.bMainCompNo,
                0,
                pRt.bNonceToken,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetItemSerialResult> GetItemSerial(GetItemSerialRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetItemSerial(
                pRt.pRowID,
                pRt.pLang
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetItemSerialLstByItemResult> GetItemSerialLstByItem(GetItemSerialLstByItemRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetItemSerialLstByItem(
                pRt.pItemRid,
                pRt.pPurchaseRid,
                pRt.pLangCd,
                pRt.pStatus,
                pRt.pPageNum,
                pRt.pPageSize
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region Vendor
        public List<SetVendorResult> SetVendor(SetVendorRt pRt, ref int? pErrCode, ref string pMsg) {
            var pXML = XElement.Parse(Transform.ToXML(pRt.pLst).InnerXml);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetVendor(
                pXML,
                pRt.bMainCompNo,
                0,
                pRt.bNonceToken,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetVendorResult> GetVendor(GetVendorRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetVendor(pRt.pRowID), pRt, ref pMsg);

            return _lst;
        }

        public List<GetVendorLstResult> GetVendorLst(GetVendorLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetVendorLst(
                pRt.pName,
                pRt.pTel,
                pRt.pStatus,
                pRt.pPageNum,
                pRt.pPageSize
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region Warehouse
        public List<SetWarehouseResult> SetWarehouse(SetWarehouseRt pRt, ref int? pErrCode, ref string pMsg) {
            var pXML = XElement.Parse(Transform.ToXML(pRt.pLst).InnerXml);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetWarehouse(
                pXML,
                pRt.bMainCompNo,
                0,
                pRt.bNonceToken,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetWarehouseResult> GetWarehouse(GetWarehouseRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetWarehouse(pRt.pRowID), pRt, ref pMsg);

            return _lst;
        }

        public List<GetWarehouseLstResult> GetWarehouseLst(GetWarehouseLstRt pRt, ref string pMsg) {
            var pXML = pRt.pWarehouseRidXML == null ? null : XElement.Parse(Transform.ToXML(pRt.pWarehouseRidXML).InnerXml);

            var _lst = this.CRM_Get(_dc => _dc.GetWarehouseLst(
                pRt.pRowID,
                pRt.pName,
                pRt.pDepartmentCode,
                pRt.pCounterRid,
                pRt.pIsDefault,
                pXML,
                pRt.pStatus,
                pRt.pPageNum,
                pRt.pPageSize
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region Purchase
        public List<SetPurchaseResult> SetPurchase(SetPurchaseRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetPurchaseResult> _rtnLst = new List<SetPurchaseResult>();

            var option = new TransactionOptions {
                IsolationLevel = IsolationLevel.ReadCommitted,
                Timeout = TimeSpan.FromSeconds(_TransactionScopeTimeOut)
            };

            using (var _ts = new TransactionScope(TransactionScopeOption.Required, option)) {
                try {
                    using (var _dc = new InventoryDataContext(crmConnectionString)) {
                        _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                        XElement pXML = null;
                        string _pXMLStr = string.Empty;

                        if (pRt.pLst != null) {
                            foreach (var item in pRt.pLst) {
                                item.wMaturityDate = !string.IsNullOrEmpty(item?.wMaturityDt) ? Convert.ToDateTime(item.wMaturityDt) : item.wMaturityDate;
                                item.wCrtDt = !string.IsNullOrEmpty(item?.wCrtDateTime) ? Convert.ToDateTime(item.wCrtDateTime) : item.wCrtDt;
                                item.wUpdDt = !string.IsNullOrEmpty(item?.wUpDateTime) ? Convert.ToDateTime(item.wUpDateTime) : item.wUpdDt;
                            }
                            pRt.pLst.ForEach(item => item.wMaturityDate = !string.IsNullOrEmpty(item?.wMaturityDt) ? Convert.ToDateTime(item.wMaturityDt) : item.wMaturityDate);
                        }

                        if (pRt.pDtlLst != null)
                            pRt.pDtlLst.ForEach(item => item.wValidDate = !string.IsNullOrEmpty(item?.wValidDt) ? Convert.ToDateTime(item.wValidDt) : item.wValidDate);

                        if (pRt.pDtlLst != null) {
                            List<GetPurchaseDtlResult> _dtl = pRt.pDtlLst.Where(q => q.RecordState != "I").ToList();
                            if (_dtl != null && _dtl.Count > 0) {
                                _pXMLStr = Transform.ToXML(_dtl).InnerXml;
                                pXML = XElement.Parse(_pXMLStr);
                                _dc.SetPurchaseDtl(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                            }
                        }

                        _pXMLStr = Transform.ToXML(pRt.pLst).InnerXml;
                        pXML = XElement.Parse(_pXMLStr);
                        _rtnLst = _dc.SetPurchase(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                        if (_rtnLst != null && _rtnLst.Count() > 0) {
                            if (pRt.pDtlLst != null) {
                                List<GetPurchaseDtlResult> _dtl = pRt.pDtlLst.Where(q => q.RecordState == "I").ToList();
                                if (_dtl != null && _dtl.Count > 0) {

                                    long _newRid = 0;
                                    _newRid = _rtnLst.Where(x => x.RowID != pRt.pLst.Where(q => q.RowID > 0).FirstOrDefault().RowID).FirstOrDefault().RowID;
                                    if (_newRid == 0) {
                                        throw new Exception("No New RowID Return");
                                    }
                                    _dtl.ForEach(fe => fe.wPurchaseRid = _newRid);
                                    _pXMLStr = Transform.ToXML(_dtl).InnerXml;
                                    pXML = XElement.Parse(_pXMLStr);
                                    _dc.SetPurchaseDtl(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                                }
                            }
                            // When Purchase Order Remove, update mItemSerial's Status
                            if (pRt.pLst.Where(q => q.RecordState == "D").ToList().Count > 0) {
                                List<GetItemSerialLstByItemResult> _itemSerialDtl = new List<GetItemSerialLstByItemResult>();
                                List<GetItemSerialResult> _itemSerialChg = new List<GetItemSerialResult>();
                                foreach (GetPurchaseResult _hdr in pRt.pLst.Where(q => q.RecordState == "D").ToList()) {
                                    List<GetPurchaseDtlLstResult> _rtnDtlLst = _dc.GetPurchaseDtlLst(_hdr.RowID, "zh-TW").ToList();
                                    foreach (GetPurchaseDtlLstResult _dtlLst in _rtnDtlLst) {
                                        _itemSerialDtl = _dc.GetItemSerialLstByItem(_dtlLst.wItemRid, _dtlLst.wPurchaseRid, "zh-TW", 'A', 1, 9999).ToList();
                                        foreach (GetItemSerialLstByItemResult _itemSerial in _itemSerialDtl) {
                                            GetItemSerialResult _result = new GetItemSerialResult();
                                            _result = RollsMary.Share.Utils.CastWithPropertyNames<GetItemSerialResult>(_itemSerial);
                                            _result.RecordState = "D";
                                            _result.wUpdBy = pRt.pLst.FirstOrDefault().wUpdBy;
                                            _result.wUpdDt = !string.IsNullOrEmpty(pRt.pLst[0]?.wUpDateTime) ? Convert.ToDateTime(pRt.pLst[0].wUpDateTime) : DateTime.Now; ;
                                            _itemSerialChg.Add(_result);
                                        }
                                    }

                                }

                                if (_itemSerialChg != null && _itemSerialChg.Count > 0) {
                                    _pXMLStr = Transform.ToXML(_itemSerialChg).InnerXml;
                                    pXML = XElement.Parse(_pXMLStr);
                                    List<SetItemSerialResult> _rtnItemLst = _dc.SetItemSerial(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                                }
                            }
                        }


                        if (pRt.pLst != null && pRt.pLst.Count() > 0
                            && pRt.pDtlLst != null && pRt.pDtlLst.Count() > 0) {
                            List<RecalInventoryRt> _riRt = new List<RecalInventoryRt>();

                            foreach (GetPurchaseDtlResult _gpdr in pRt.pDtlLst) {
                                _riRt.Add(new RecalInventoryRt() {
                                    wInWarehouseRid = pRt.pLst[0].wInWarehouseRid,
                                    wItemRid = _gpdr.wItemRid,
                                    wOutWarehouseRid = 0,
                                    wPurchaseRid = _gpdr.wPurchaseRid
                                });
                            }

                            XElement pRecalXML = null;
                            string _pRecalXMLStr = Transform.ToXML(_riRt).InnerXml;
                            pRecalXML = XElement.Parse(_pRecalXMLStr);
                            _dc.RecalInventory(pRecalXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg);
                        }

                        // For Recal Inventory                                
                        if (pRt != null && pRt.pLst.Count > 0 && pRt.pLst.Select(s => s.RowID).FirstOrDefault() > 0) {
                            List<GetPurchaseResult> _hdrLst = _dc.GetPurchase(pRt.pLst.Select(s => s.RowID).FirstOrDefault(), pRt.pLangCd).ToList();
                            if (_hdrLst != null && _hdrLst.Count() > 0) {
                                GetPurchaseResult _hdrRec = _hdrLst.FirstOrDefault();
                                _hdrRec.wUpdDt = !string.IsNullOrEmpty(pRt.pLst[0]?.wUpDateTime) ? Convert.ToDateTime(pRt.pLst[0].wUpDateTime) : DateTime.Now;
                                _hdrRec.RecordState = "U";
                                List<GetPurchaseResult> _changeLst = new List<GetPurchaseResult>();
                                _changeLst.Add(_hdrRec);
                                _pXMLStr = Transform.ToXML(_changeLst).InnerXml;
                                pXML = XElement.Parse(_pXMLStr);
                                List<SetPurchaseResult> _rtnChangeLst = _dc.SetPurchase(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                            }
                        }
                    }

                    if (pRt.pIsUnitTest == "Y" && AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {   // Unit Test
                        _ts.Dispose();
                        pMsg = "OK";
                    } else if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        _ts.Complete();
                        pMsg = "OK";
                    }

                } catch (Exception _ex) {
                    _ts.Dispose();
                    pMsg = _ex.Message;
                    AcsUtils.WriteEvtLog("", _ex);
                    throw new Exception(_ex.Message);
                }
            }
            return _rtnLst;
        }

        public List<GetPurchaseResult> GetPurchase(GetPurchaseRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetPurchase(pRt.pRowID, pRt.pLangCd), pRt, ref pMsg);

            return _lst;
        }

        public List<GetPurchaseLstResult> GetPurchaseLst(GetPurchaseLstRt pRt, ref string pMsg) {
            var pXML = pRt.pWarehouseRidXML == null ? null : XElement.Parse(Transform.ToXML(pRt.pWarehouseRidXML).InnerXml);

            var _lst = this.CRM_Get(_dc => _dc.GetPurchaseLst(
                pRt.pLotNo,
                pRt.pVendorRid,
                pRt.pAgentCodeIn,
                pRt.pGuestCodeIn,
                pRt.pCategoryRid,
                pRt.pFromDt,
                pRt.pToDt,
                pRt.pFromExpiryDt,
                pRt.pToExpiryDt,
                pRt.pType,
                pRt.pIsExpired,
                pRt.pPurchaseStatus,
                pRt.pDepartmentCode,
                pRt.pSaleStatus,
                pXML,
                pRt.pStatus,
                pRt.pLang,
                pRt.pPageNum,
                pRt.pPageSize
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<SetPurchaseDtlResult> SetPurchaseDtl(SetPurchaseDtlRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetPurchaseDtlResult> _rtnLst = new List<SetPurchaseDtlResult>();

            try {
                var option = new TransactionOptions {
                    IsolationLevel = IsolationLevel.ReadCommitted,
                    Timeout = TimeSpan.FromSeconds(_TransactionScopeTimeOut)
                };

                using (var _ts = new TransactionScope(TransactionScopeOption.Required, option)) {
                    try {
                        using (InventoryDataContext _dc = new InventoryDataContext(crmConnectionString)) {
                            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                            XElement pXML = null;

                            if (!string.IsNullOrEmpty(pRt?.pLst[0].wValidDt)) {
                                pRt.pLst[0].wValidDate = Convert.ToDateTime(pRt.pLst[0].wValidDt);
                            }

                            string _pXMLStr = Transform.ToXML(pRt.pLst).InnerXml;
                            pXML = XElement.Parse(_pXMLStr);

                            _rtnLst = _dc.SetPurchaseDtl(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();

                            if (_rtnLst != null && _rtnLst.Count() > 0) {
                                long _refRid = 0;
                                decimal _totalCost = 0;
                                _refRid = pRt.pLst[0].wPurchaseRid;

                                if (_refRid > 0) {
                                    // Get Details List
                                    List<GetPurchaseDtlLstResult> _dtlList = _dc.GetPurchaseDtlLst(_refRid, "zh-TW").ToList();
                                    if (_dtlList != null && _dtlList.Count() > 0) {
                                        _totalCost = _dtlList.Sum(x => x.wUnitCost * x.wQty * x.wCurrRate);
                                    }

                                    // Get Header
                                    List<GetPurchaseResult> _hdrList = _dc.GetPurchase(_refRid, pRt.pLangCd).ToList();
                                    if (_hdrList != null && _hdrList.Count() > 0) {
                                        GetPurchaseResult _hdrRec = _hdrList.FirstOrDefault();
                                        _hdrRec.wCost = _hdrRec.wCurrRate == 0 ? 0 : (_totalCost / _hdrRec.wCurrRate);
                                        _hdrRec.wUpdBy = pRt.pLst.FirstOrDefault().wUpdBy;
                                        _hdrRec.RecordState = "U";
                                        List<GetPurchaseResult> _changeLst = new List<GetPurchaseResult>();
                                        _changeLst.Add(_hdrRec);
                                        _pXMLStr = Transform.ToXML(_changeLst).InnerXml;
                                        pXML = XElement.Parse(_pXMLStr);
                                        List<SetPurchaseResult> _rtnChangeLst = _dc.SetPurchase(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                                    }
                                }

                                // When Purchase Order Details Removed, update mItemSerial's Status
                                if (pRt.pLst.Where(q => q.RecordState == "D").ToList().Count > 0) {
                                    List<GetItemSerialLstByItemResult> _itemSerialDtl = new List<GetItemSerialLstByItemResult>();
                                    List<GetItemSerialResult> _itemSerialChg = new List<GetItemSerialResult>();

                                    foreach (GetPurchaseDtlResult _dtlLst in pRt.pLst.Where(q => q.RecordState == "D").ToList()) {
                                        _itemSerialDtl = _dc.GetItemSerialLstByItem(_dtlLst.wItemRid, _dtlLst.wPurchaseRid, "zh-TW", 'A', 1, 9999).ToList();
                                        foreach (GetItemSerialLstByItemResult _itemSerial in _itemSerialDtl) {
                                            GetItemSerialResult _result = new GetItemSerialResult();
                                            _result = RollsMary.Share.Utils.CastWithPropertyNames<GetItemSerialResult>(_itemSerial);
                                            _result.RecordState = "D";
                                            _result.wUpdBy = pRt.pLst.FirstOrDefault().wUpdBy;
                                            _result.wUpdDt = System.DateTime.Now;
                                            _itemSerialChg.Add(_result);
                                        }
                                    }

                                    if (_itemSerialChg != null && _itemSerialChg.Count > 0) {
                                        _pXMLStr = Transform.ToXML(_itemSerialChg).InnerXml;
                                        pXML = XElement.Parse(_pXMLStr);
                                        List<SetItemSerialResult> _rtnItemLst = _dc.SetItemSerial(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                                    }
                                }

                                // For Recal Inventory                                
                                List<GetPurchaseResult> _hdrLst = _dc.GetPurchase(_refRid, pRt.pLangCd).ToList();
                                if (_hdrLst != null && _hdrLst.Count() > 0) {
                                    GetPurchaseResult _hdrRec = _hdrLst.FirstOrDefault();
                                    _hdrRec.wUpdDt = DateTime.Now;
                                    _hdrRec.RecordState = "U";
                                    List<GetPurchaseResult> _changeLst = new List<GetPurchaseResult>();
                                    _changeLst.Add(_hdrRec);
                                    _pXMLStr = Transform.ToXML(_changeLst).InnerXml;
                                    pXML = XElement.Parse(_pXMLStr);
                                    List<SetPurchaseResult> _rtnChangeLst = _dc.SetPurchase(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                                }
                            }

                            if (pRt.pIsUnitTest == "Y" && AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {   // Unit Test
                                _ts.Dispose();
                                pMsg = "OK";
                            } else if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                                _ts.Complete();
                                pMsg = "OK";
                            }
                        }
                    } catch (Exception _ex) {
                        _ts.Dispose();
                        pMsg = _ex.Message;
                        AcsUtils.WriteEvtLog("", _ex);
                        throw new Exception(_ex.Message);
                    }
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPurchaseDtlResult> GetPurchaseDtl(GetPurchaseDtlRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetPurchaseDtl(pRt.pPurchaseRid), pRt, ref pMsg);

            return _lst;
        }

        public List<GetPurchaseDtlLstResult> GetPurchaseDtlLst(GetPurchaseDtlLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetPurchaseDtlLst(pRt.pPurchaseRid, pRt.pLangCd), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region Stock Adjustment
        public List<SetStockAdjustmentResult> ActionInventoryStockAdjustment(ActionInventoryStockAdjustmentRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetStockAdjustmentResult> _rtnLst = new List<SetStockAdjustmentResult>();
            List<SetStockAdjustmentDtlResult> _rtnDtlLst = new List<SetStockAdjustmentDtlResult>();
            List<SetStockAdjustmentItemResult> _rtnItemLst = new List<SetStockAdjustmentItemResult>();

            try {
                var option = new TransactionOptions {
                    IsolationLevel = IsolationLevel.ReadCommitted,
                    Timeout = TimeSpan.FromSeconds(_TransactionScopeTimeOut)
                };
                using (var _ts = new TransactionScope(TransactionScopeOption.Required, option)) {
                    try {
                        using (InventoryDataContext _dc = new InventoryDataContext(crmConnectionString)) {
                            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                            XElement pXML = null;
                            XElement pXMLDtl = null;
                            XElement pXMLItem = null;

                            if (pRt?.pLst == null || pRt.pLst.Count <= 0) {
                                return _rtnLst;
                            }

                            //insert or update StockAdjustment

                            string _pXMLStr = Transform.ToXML(pRt.pLst).InnerXml;
                            pXML = XElement.Parse(_pXMLStr);
                            _rtnLst = _dc.SetStockAdjustment(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                            if (_rtnLst != null && _rtnLst.Count() > 0 && pRt?.pDtlLst != null && pRt.pDtlLst.Count > 0) {
                                long _stockAdjustmentRid = _rtnLst.FirstOrDefault().RowID;
                                long _updBy = pRt.pLst.Select(s => s.wUpdBy).FirstOrDefault();

                                // 移除新增但又被删除的记录
                                pRt.pDtlLst.RemoveAll(item => item.RowID < 9999 && item.RecordState == "D");

                                //update LstDtl Refid and updBy
                                pRt.pDtlLst.ForEach(item => { item.wStockAdjustmentRid = _stockAdjustmentRid; item.wUpdBy = _updBy; });

                                //insert or update StockAdjustmentDtl
                                string _pXMLDtl = Transform.ToXML(pRt.pDtlLst).InnerXml;
                                pXMLDtl = XElement.Parse(_pXMLDtl);
                                _rtnDtlLst = _dc.SetStockAdjustmentDtl(pXMLDtl, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();


                                if (_rtnDtlLst != null && _rtnDtlLst.Count > 0 && pRt.pItemLst != null && pRt.pItemLst.Count > 0) {

                                    List<GetStockAdjustmentItemLstResult> _pItemList = new List<GetStockAdjustmentItemLstResult>();
                                    var _pItemLst = pRt.pItemLst.Select(item => RollsMary.Share.Utils.CloneObject(item))?.ToArray();
                                    if (_pItemLst != null) {
                                        foreach (GetStockAdjustmentItemLstResult _rc in _pItemLst) {
                                            _pItemList.Add((GetStockAdjustmentItemLstResult)RollsMary.Share.Utils.CloneObject(_rc));
                                        }
                                    }

                                    //移除新增但又被删除的记录
                                    foreach (var item in _pItemList) {
                                        ////移除新增但又被删除的记录
                                        //if (item.RowID < 9999 && item.RecordState == "D") {
                                        //    pRt.pItemLst.Remove(item);
                                        //    continue;
                                        //}

                                        ////移除 新增的item，DtlRefId  沒有更新到的
                                        //if (!_rtnDtlLst.Any(result => result.TempRowID == item.wStockAdjustmentDtlRid && item.wStockAdjustmentDtlRid < 9999)) {
                                        //    pRt.pItemLst.Remove(item);
                                        //    continue;
                                        //}

                                        //update item
                                        if (item.wStockAdjustmentDtlRid < 9999) {//如果是新增的 則要設置refID
                                            item.wStockAdjustmentDtlRid = _rtnDtlLst.FirstOrDefault(result => result.TempRowID == item.TempRowID).RowID;
                                        }

                                        pRt.pItemLst.Where(result => result.RowID == item.RowID && result.TempRowID == item.TempRowID).ToList().ForEach(result => { result.wUpdBy = _updBy; result.wStockAdjustmentDtlRid = item.wStockAdjustmentDtlRid; });
                                    }

                                    string _pXMLItem = Transform.ToXML(pRt.pItemLst).InnerXml;
                                    pXMLItem = XElement.Parse(_pXMLItem);
                                    _rtnItemLst = _dc.SetStockAdjustmentItem(pXMLItem, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();

                                    // Recal Stock Invenotry
                                    List<GetStockAdjustmentResult> _hdr = _dc.GetStockAdjustment(_stockAdjustmentRid).ToList();
                                    if (_hdr != null && _hdr.Count() > 0) {
                                        _hdr.ForEach(fe => fe.wUpdDt = DateTime.Now);
                                        _hdr.ForEach(fe => fe.RecordState = "U");
                                        _pXMLStr = Transform.ToXML(_hdr).InnerXml;
                                        pXML = XElement.Parse(_pXMLStr);

                                        var _hdrRtn = _dc.SetStockAdjustment(pXML, pRt.bMainCompNo, 0, "", ref pErrCode, ref pMsg).ToList();
                                    }
                                }
                            }
                        }

                        if (pRt.pIsUnitTest == "Y" && AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {   // Unit Test
                            _ts.Dispose();
                            pMsg = "OK";
                        } else if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                            _ts.Complete();
                            pMsg = "OK";
                        }
                    } catch (System.Exception _ex) {
                        _ts.Dispose();
                        pMsg = _ex.Message;
                        AcsUtils.WriteEvtLog("", _ex);
                        throw new Exception(_ex.Message);
                    }
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetStockAdjustmentResult> SetStockAdjustment(SetStockAdjustmentRt pRt, ref int? pErrCode, ref string pMsg) {
            var pXML = XElement.Parse(Transform.ToXML(pRt.pLst).InnerXml);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetStockAdjustment(
                pXML,
                pRt.bMainCompNo,
                0,
                pRt.bNonceToken,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetStockAdjustmentResult> GetStockAdjustment(GetStockAdjustmentRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetStockAdjustment(pRt.pRowID), pRt, ref pMsg);

            return _lst;
        }

        public List<GetStockAdjustmentLstResult> GetStockAdjustmentLst(GetStockAdjustmentLstRt pRt, ref string pMsg) {
            var pXML = pRt.pWarehouseRidXML == null ? null : XElement.Parse(Transform.ToXML(pRt.pWarehouseRidXML).InnerXml);

            var _lst = this.CRM_Get(_dc => _dc.GetStockAdjustmentLst(
                pRt.pWarehouseRid,
                pRt.pAdjustFromDt,
                pRt.pAdjustToDt,
                pRt.pAdjustmentStatus,
                pRt.pAgentCodeIn,
                pRt.pDepartmentCode,
                pXML,
                pRt.pLang,
                pRt.pStatus,
                pRt.pPageNum,
                pRt.pPageSize
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<SetStockAdjustmentItemResult> SetStockAdjustmentItem(SetStockAdjustmentItemRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetStockAdjustmentItemResult> _rtnLst = new List<SetStockAdjustmentItemResult>();

            try {
                var option = new TransactionOptions {
                    IsolationLevel = IsolationLevel.ReadCommitted,
                    Timeout = TimeSpan.FromSeconds(_TransactionScopeTimeOut)
                };

                using (var _ts = new TransactionScope(TransactionScopeOption.Required, option)) {
                    try {
                        using (InventoryDataContext _dc = new InventoryDataContext(crmConnectionString)) {
                            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                            XElement pXML = null;
                            string _pXMLStr = Transform.ToXML(pRt.pLst).InnerXml;
                            pXML = XElement.Parse(_pXMLStr);
                            _rtnLst = _dc.SetStockAdjustmentItem(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();

                            if (_rtnLst != null && _rtnLst.Count() > 0) {
                                long _refRid = 0;
                                decimal _totalCost = 0;
                                int _totalQty = 0;
                                long _topRid = 0;

                                _refRid = pRt.pLst[0].wStockAdjustmentDtlRid;

                                if (_refRid > 0) {
                                    // Update Stock Adjusment Item Details
                                    // Get Details List
                                    List<GetStockAdjustmentItemLstResult> _dtlList = _dc.GetStockAdjustmentItemLst(_refRid, "zh-TW", 'A', 1, 999999).ToList();

                                    if (_dtlList != null && _dtlList.Count() > 0) {
                                        _totalCost = _dtlList.Sum(x => (x.wUnitCostHKD ?? 0) * x.wQty);
                                        _totalQty = _dtlList.Sum(x => x.wQty);
                                    }

                                    // Get and Update upper level
                                    List<GetStockAdjustmentDtlResult> _upLvlList = _dc.GetStockAdjustmentDtl(_refRid).ToList();
                                    if (_upLvlList != null && _upLvlList.Count() > 0) {
                                        GetStockAdjustmentDtlResult _upLvlRec = _upLvlList.FirstOrDefault();
                                        _topRid = _upLvlRec.wStockAdjustmentRid;
                                        _upLvlRec.wTotalCostHKD = _totalCost;
                                        _upLvlRec.wItemQty = _totalQty;
                                        _upLvlRec.wUpdBy = pRt.pLst.FirstOrDefault().wUpdBy;
                                        _upLvlRec.RecordState = "U";
                                        List<GetStockAdjustmentDtlResult> _changeLst = new List<GetStockAdjustmentDtlResult>();
                                        _changeLst.Add(_upLvlRec);
                                        _pXMLStr = Transform.ToXML(_changeLst).InnerXml;
                                        pXML = XElement.Parse(_pXMLStr);
                                        List<SetStockAdjustmentDtlResult> _rtnChangeLst = _dc.SetStockAdjustmentDtl(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();

                                        // Get and Update Top Level
                                        List<GetStockAdjustmentResult> _topLvlList = _dc.GetStockAdjustment(_topRid).ToList();
                                        if (_topLvlList != null && _topLvlList.Count() > 0) {
                                            GetStockAdjustmentResult _topLvlRec = _topLvlList.FirstOrDefault();
                                            _topLvlRec.wUpdDt = (DateTime)DateTime.Now;
                                            _topLvlRec.RecordState = "U";
                                            List<GetStockAdjustmentResult> _changeTopLst = new List<GetStockAdjustmentResult>();
                                            _changeTopLst.Add(_topLvlRec);
                                            _pXMLStr = Transform.ToXML(_changeTopLst).InnerXml;
                                            pXML = XElement.Parse(_pXMLStr);
                                            List<SetStockAdjustmentResult> _rtnChangeTopLst = _dc.SetStockAdjustment(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                                        }
                                    }
                                }
                            }
                        }

                        if (pRt.pIsUnitTest == "Y" && AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {   // Unit Test
                            _ts.Dispose();
                            pMsg = "OK";
                        } else if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                            _ts.Complete();
                            pMsg = "OK";
                        }
                    } catch (Exception _ex) {
                        _ts.Dispose();
                        pMsg = _ex.Message;
                        AcsUtils.WriteEvtLog("", _ex);
                        throw new Exception(_ex.Message);
                    }
                }

                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetStockAdjustmentItemResult> GetStockAdjustmentItem(GetStockAdjustmentItemRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetStockAdjustmentItem(pRt.pRowID), pRt, ref pMsg);

            return _lst;
        }

        public List<GetStockAdjustmentDtlLstResult> GetStockAdjustmentDtlLst(GetStockAdjustmentDtlLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetStockAdjustmentDtlLst(
                pRt.pStockAdjustmentRid,
                pRt.pLang,
                pRt.pStatus,
                pRt.pPageNum,
                pRt.pPageSize
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region Stock Movement
        public List<SetStockMovementResult> ActionInventoryStockMovement(ActionInventoryStockMovementRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetStockMovementResult> _rtnLst = new List<SetStockMovementResult>();
            List<SetStockMovementDtlResult> _rtnDtlLst = new List<SetStockMovementDtlResult>();
            List<SetStockMovementItemResult> _rtnItemLst = new List<SetStockMovementItemResult>();

            try {
                var option = new TransactionOptions {
                    IsolationLevel = IsolationLevel.ReadCommitted,
                    Timeout = TimeSpan.FromSeconds(_TransactionScopeTimeOut)
                };
                using (var _ts = new TransactionScope(TransactionScopeOption.Required, option)) {
                    try {
                        using (InventoryDataContext _dc = new InventoryDataContext(crmConnectionString)) {

                            XElement pXMLStockMovement = null;
                            XElement pXMLStockMovementDtl = null;
                            XElement pXMLStockMovementItem = null;

                            if (pRt?.pLst == null && pRt.pLst.Count <= 0) {
                                return _rtnLst;
                            }

                            // insert or update Movement

                            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                            string _pXMLMovement = Transform.ToXML(pList: pRt.pLst).InnerXml;
                            pXMLStockMovement = XElement.Parse(_pXMLMovement);
                            _rtnLst = _dc.SetStockMovement(pXMLStockMovement, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg)?.ToList();

                            if (_rtnLst != null && _rtnLst.Count() > 0 && pRt?.pDtlLst != null && pRt.pDtlLst.Count > 0) {

                                long _movementRid = _rtnLst.FirstOrDefault().RowID;
                                long _updBy = pRt.pLst.Select(s => s.wUpdBy).FirstOrDefault();

                                //insert or Update Dtl

                                //移除 新增但又被刪除的記錄
                                pRt.pDtlLst.RemoveAll(item => item.RowID < 9999 && item.RecordState == "D");
                                pRt.pDtlLst.ForEach(item => { item.wStockMovementRid = _movementRid; item.wUpdBy = _updBy; });

                                string _pXMLMovementDtl = Transform.ToXML(pList: pRt.pDtlLst).InnerXml;
                                pXMLStockMovementDtl = XElement.Parse(_pXMLMovementDtl);

                                _rtnDtlLst = _dc.SetStockMovementDtl(pXMLStockMovementDtl, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();

                                if (_rtnDtlLst != null && _rtnDtlLst.Count > 0 && pRt?.pItemLst != null && pRt.pItemLst.Count > 0) {
                                    //insert or Update Item

                                    List<GetStockMovementItemLstResult> _pItemList = new List<GetStockMovementItemLstResult>();
                                    var _pItemLst = pRt.pItemLst.Select(item => RollsMary.Share.Utils.CloneObject(item))?.ToArray();
                                    if (_pItemLst != null) {
                                        foreach (GetStockMovementItemLstResult _rc in _pItemLst) {
                                            _pItemList.Add((GetStockMovementItemLstResult)RollsMary.Share.Utils.CloneObject(_rc));
                                        }
                                    }

                                    foreach (var item in _pItemList) {

                                        //移除 新增但又被刪除的記錄
                                        if (item.RowID < 9999 && item.RecordState == "D") {
                                            pRt.pItemLst.Remove(item);
                                            continue;
                                        }

                                        //移除 新增的item，DtlRefId  沒有更新到的
                                        if (!_rtnDtlLst.Any(result => result.TempRowID == item.wStockMovementDtlRid && item.wStockMovementDtlRid < 9999)) {
                                            pRt.pItemLst.Remove(item);
                                            continue;
                                        }

                                        //update item
                                        if (item.wStockMovementDtlRid < 9999) {//如果是新增的 則要設置refID
                                            item.wStockMovementDtlRid = _rtnDtlLst.FirstOrDefault(result => result.TempRowID == item.wStockMovementDtlRid).RowID;
                                        }

                                        pRt.pItemLst.Where(result => result.RowID == item.RowID).ToList().ForEach(result => { result.wUpdBy = _updBy; result.wStockMovementDtlRid = item.wStockMovementDtlRid; });

                                    }


                                    string _pXMLMovementItem = Transform.ToXML(pList: pRt.pItemLst).InnerXml;
                                    pXMLStockMovementItem = XElement.Parse(_pXMLMovementItem);

                                    _rtnItemLst = _dc.SetStockMovementItem(pXMLStockMovementItem, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();


                                    // Recal Stock Invenotry
                                    List<GetStockMovementResult> _hdr = _dc.GetStockMovement(_movementRid).ToList();
                                    if (_hdr != null && _hdr.Count() > 0) {
                                        _hdr.ForEach(fe => fe.wUpdDt = DateTime.Now);
                                        _hdr.ForEach(fe => fe.RecordState = "U");
                                        _pXMLMovement = Transform.ToXML(_hdr).InnerXml;
                                        pXMLStockMovement = XElement.Parse(_pXMLMovement);

                                        var _hdrRtn = _dc.SetStockMovement(pXMLStockMovement, pRt.bMainCompNo, 0, "", ref pErrCode, ref pMsg).ToList();
                                    }
                                }
                            }

                        }

                        if (pRt.pIsUnitTest == "Y" && AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {   // Unit Test
                            _ts.Dispose();
                            pMsg = "OK";
                        } else if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                            _ts.Complete();
                            pMsg = "OK";
                        }
                    } catch (System.Exception _ex) {
                        _ts.Dispose();
                        pMsg = _ex.Message;
                        AcsUtils.WriteEvtLog("", _ex);
                        throw new Exception(_ex.Message);
                    }
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetStockMovementResult> SetStockMovement(SetStockMovementRt pRt, ref int? pErrCode, ref string pMsg) {
            var pXML = XElement.Parse(Transform.ToXML(pRt.pLst).InnerXml);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetStockMovement(
                pXML,
                pRt.bMainCompNo,
                0,
                pRt.bNonceToken,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetStockMovementResult> GetStockMovement(GetStockMovementRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetStockMovement(pRt.pRowID), pRt, ref pMsg);

            return _lst;
        }

        public List<GetStockMovementLstResult> GetStockMovementLst(GetStockMovementLstRt pRt, ref string pMsg) {
            var pOutWarehouseXML = pRt.pOutWarehouseRidXML == null ? null : XElement.Parse(Transform.ToXML(pRt.pOutWarehouseRidXML).InnerXml);
            var pInWarehouseXML = pRt.pInWarehouseRidXML == null ? null : XElement.Parse(Transform.ToXML(pRt.pInWarehouseRidXML).InnerXml);

            var _lst = this.CRM_Get(_dc => _dc.GetStockMovementLst(
                pRt.pWarehouseInRid,
                pRt.pWarehouseOutRid,
                pRt.pOutFromDt,
                pRt.pOutToDt,
                pRt.pInFromDt,
                pRt.pInToDt,
                pRt.pMovementStatus,
                pRt.pAgentCodeIn,
                pRt.pOutDepartmentCode,
                pOutWarehouseXML,
                pRt.pInDepartmentCode,
                pInWarehouseXML,
                pRt.pLang,
                pRt.pStatus,
                pRt.pPageNum,
                pRt.pPageSize
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<SetStockMovementItemResult> SetStockMovementItem(SetStockMovementItemRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetStockMovementItemResult> _rtnLst = new List<SetStockMovementItemResult>();

            try {
                var option = new TransactionOptions {
                    IsolationLevel = IsolationLevel.ReadCommitted,
                    Timeout = TimeSpan.FromSeconds(_TransactionScopeTimeOut)
                };

                using (var _ts = new TransactionScope(TransactionScopeOption.Required, option)) {
                    try {
                        using (InventoryDataContext _dc = new InventoryDataContext(crmConnectionString)) {
                            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                            XElement pXML = null;
                            string _pXMLStr = Transform.ToXML(pRt.pLst).InnerXml;
                            pXML = XElement.Parse(_pXMLStr);
                            _rtnLst = _dc.SetStockMovementItem(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();

                            if (_rtnLst != null && _rtnLst.Count() > 0) {
                                long _refRid = 0;
                                decimal _totalCost = 0;
                                int _totalQty = 0;
                                long _topRid = 0;

                                _refRid = pRt.pLst[0].wStockMovementDtlRid;

                                if (_refRid > 0) {
                                    // Update Stock Movement Item Details
                                    // Get Details List
                                    List<GetStockMovementItemLstResult> _dtlList = _dc.GetStockMovementItemLst(_refRid, "zh-TW", 'A', 1, 999999).ToList();

                                    if (_dtlList != null && _dtlList.Count() > 0) {
                                        _totalCost = _dtlList.Sum(x => x.wUnitCostHKD * x.wQty);
                                        _totalQty = _dtlList.Sum(x => x.wQty);
                                    }

                                    // Get up level
                                    List<GetStockMovementDtlResult> _upLvlList = _dc.GetStockMovementDtl(_refRid).ToList();

                                    if (_upLvlList != null && _upLvlList.Count() > 0) {
                                        GetStockMovementDtlResult _upLvlRec = _upLvlList.FirstOrDefault();
                                        _topRid = _upLvlRec.wStockMovementRid;
                                        if (pRt.bFromIPadUserId != null) {
                                            _upLvlRec.wSalesType = pRt.bFromIPadUserId;
                                            _upLvlRec.wItemRid = Convert.ToInt64(pRt.bTraceID);
                                        }
                                        _upLvlRec.wTotalCostHKD = _totalCost;
                                        _upLvlRec.wItemQty = _totalQty;
                                        _upLvlRec.wUpdBy = pRt.pLst.FirstOrDefault().wUpdBy;
                                        _upLvlRec.RecordState = "U";

                                        List<GetStockMovementDtlResult> _changeLst = new List<GetStockMovementDtlResult>();
                                        _changeLst.Add(_upLvlRec);
                                        _pXMLStr = Transform.ToXML(_changeLst).InnerXml;
                                        pXML = XElement.Parse(_pXMLStr);
                                        pXML.Element("Record").SetAttributeValue("TempRowID", 0);
                                        List<SetStockMovementDtlResult> _rtnChangeLst = _dc.SetStockMovementDtl(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();

                                        // Get and Update Top Level
                                        List<GetStockMovementResult> _topLvlList = _dc.GetStockMovement(_topRid).ToList();
                                        if (_topLvlList != null && _topLvlList.Count() > 0) {
                                            GetStockMovementResult _topLvlRec = _topLvlList.FirstOrDefault();
                                            if (pRt.bToken != null) {
                                                _topLvlRec.wOutWarehouseRid = Convert.ToInt64(pRt.bToken);
                                            }
                                            _topLvlRec.wUpdDt = (DateTime)DateTime.Now;
                                            _topLvlRec.RecordState = "U";
                                            List<GetStockMovementResult> _changeTopLst = new List<GetStockMovementResult>();
                                            _changeTopLst.Add(_topLvlRec);
                                            _pXMLStr = Transform.ToXML(_changeTopLst).InnerXml;
                                            pXML = XElement.Parse(_pXMLStr);
                                            pXML.Element("Record").SetAttributeValue("TempRowID", 0);
                                            List<SetStockMovementResult> _rtnChangeTopLst = _dc.SetStockMovement(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                                        }
                                    }
                                }
                            }
                        }

                        if (pRt.pIsUnitTest == "Y" && AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {   // Unit Test
                            _ts.Dispose();
                            pMsg = "OK";
                        } else if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                            _ts.Complete();
                            pMsg = "OK";
                        }
                    } catch (Exception _ex) {
                        _ts.Dispose();
                        pMsg = _ex.Message;
                        AcsUtils.WriteEvtLog("", _ex);
                        throw new Exception(_ex.Message);
                    }

                }


                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetStockMovementItemResult> GetStockMovementItem(GetStockMovementItemRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetStockMovementItem(pRt.pRowId), pRt, ref pMsg);

            return _lst;
        }

        public List<GetStockMovementItemLstResult> GetStockMovementItemLst(GetStockMovementItemLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetStockMovementItemLst(
                pRt.pStockMovementDtlRid,
                pRt.pLang,
                pRt.pStatus,
                pRt.pPageNum,
                pRt.pPageSize
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetStockMovementDtlLstResult> GetStockMovementDtlLst(GetStockMovementDtlLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetStockMovementDtlLst(
                pRt.pStockMovementRid,
                pRt.pLang,
                pRt.pStatus,
                pRt.pPageNum,
                pRt.pPageSize
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region Stock Sales
        public List<SetStockSalesResult> ActionInventoryStockSales(ActionInventoryStockSalesRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetStockSalesResult> _rtnLst = new List<SetStockSalesResult>();
            List<SetStockSalesDtlResult> _rtnDtlLst = new List<SetStockSalesDtlResult>();
            List<SetStockSalesItemResult> _rtnItemLst = new List<SetStockSalesItemResult>();

            try {
                var option = new TransactionOptions {
                    IsolationLevel = IsolationLevel.ReadCommitted,
                    Timeout = TimeSpan.FromSeconds(_TransactionScopeTimeOut)
                };
                using (var _ts = new TransactionScope(TransactionScopeOption.Required, option)) {
                    try {
                        using (InventoryDataContext _dc = new InventoryDataContext(crmConnectionString)) {

                            XElement pXMLLst = null;
                            XElement pXMLLstDtl = null;
                            XElement pXMLLstItem = null;

                            if (pRt?.pLst == null && pRt.pLst.Count < 0) {
                                return _rtnLst;
                            }

                            //insert or update sales
                            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                            string _pXMLLst = Transform.ToXML(pRt.pLst).InnerXml;
                            pXMLLst = XElement.Parse(_pXMLLst);
                            _rtnLst = _dc.SetStockSales(pXMLLst, pRt.bMainCompNo, pRt.pCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();

                            if (_rtnLst?.Count > 0 && pRt.pDtlLst?.Count > 0) {
                                long _lstRid = _rtnLst.FirstOrDefault().RowID;
                                long _updBy = pRt.pLst.Select(s => s.wUpdBy).FirstOrDefault();

                                //删除新增但又被删除的记录
                                pRt.pDtlLst.RemoveAll(item => item.RowID < 9999 && item.RecordState == "D");
                                //update LstDtl Refid
                                pRt.pDtlLst.ForEach(item => { item.wStockSalesRid = _lstRid; item.wUpdBy = _updBy; });


                                string _pXMLLstDtl = Transform.ToXML(pRt.pDtlLst).InnerXml;
                                pXMLLstDtl = XElement.Parse(_pXMLLstDtl);
                                _rtnDtlLst = _dc.SetStockSalesDtl(pXMLLstDtl, pRt.bMainCompNo, pRt.pCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();

                                if (_rtnDtlLst?.Count > 0 && pRt.pItemLst?.Count > 0) {
                                    //insert or Update Item
                                    List<GetStockSalesItemLstResult> _pItemList = new List<GetStockSalesItemLstResult>();
                                    var _pItemLst = pRt.pItemLst.Select(item => RollsMary.Share.Utils.CloneObject(item))?.ToArray();
                                    if (_pItemLst != null) {
                                        foreach (GetStockSalesItemLstResult _rc in _pItemLst) {
                                            _pItemList.Add((GetStockSalesItemLstResult)RollsMary.Share.Utils.CloneObject(_rc));
                                        }
                                    }

                                    foreach (var item in _pItemList) {

                                        //移除 新增但又被刪除的記錄
                                        if (item.RowID < 9999 && item.RecordState == "D") {
                                            pRt.pItemLst.Remove(item);
                                            continue;
                                        }

                                        //移除 新增的item，但DtlRefId沒有更新到的
                                        if (!_rtnDtlLst.Any(result => result.TempRowID == item.wStockSalesDtlRid && item.wStockSalesDtlRid < 9999)) {
                                            pRt.pItemLst.Remove(item);
                                            continue;
                                        }

                                        //update item
                                        if (item.wStockSalesDtlRid < 9999) {//如果是新增的 則要設置refID
                                            item.wStockSalesDtlRid = _rtnDtlLst.FirstOrDefault(result => result.TempRowID == item.wStockSalesDtlRid).RowID;
                                        }

                                        pRt.pItemLst.Where(result => result.RowID == item.RowID).ToList().ForEach(result => { result.wUpdBy = _updBy; result.wStockSalesDtlRid = item.wStockSalesDtlRid; });

                                    }

                                    string _pXMLLstItem = Transform.ToXML(pList: pRt.pItemLst).InnerXml;
                                    pXMLLstItem = XElement.Parse(_pXMLLstItem);

                                    _rtnItemLst = _dc.SetStockSalesItem(pXMLLstItem, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();


                                    //Recal Stock Invenotry
                                    List<GetStockSalesResult> _hdr = _dc.GetStockSales(_lstRid).ToList();
                                    if (_hdr != null && _hdr.Count() > 0) {
                                        _hdr.ForEach(fe => fe.wUpdDt = DateTime.Now);
                                        _hdr.ForEach(fe => fe.RecordState = "U");
                                        _pXMLLst = Transform.ToXML(_hdr).InnerXml;
                                        pXMLLst = XElement.Parse(_pXMLLst);

                                        var _hdrRtn = _dc.SetStockSales(pXMLLst, pRt.bMainCompNo, pRt.pCompNo, 0, "", ref pErrCode, ref pMsg).ToList();
                                    }
                                }
                            }
                        }

                        if (pRt.pIsUnitTest == "Y" && AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {   // Unit Test
                            _ts.Dispose();
                            pMsg = "OK";
                        } else if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                            _ts.Complete();
                            pMsg = "OK";
                        }
                    } catch (System.Exception _ex) {
                        _ts.Dispose();
                        pMsg = _ex.Message;
                        AcsUtils.WriteEvtLog("", _ex);
                        throw new Exception(_ex.Message);
                    }
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetStockSalesResult> SetStockSales(SetStockSalesRt pRt, ref int? pErrCode, ref string pMsg) {
            var pXML = XElement.Parse(Transform.ToXML(pRt.pLst).InnerXml);

            var _errCode = default(int?);
            var _msg = string.Empty;

            var _result = this.CRM_Set(_dc => _dc.SetStockSales(
                pXML,
                pRt.bMainCompNo,
                pRt.pCompNo,
                0,
                pRt.bNonceToken,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _result;
        }

        public List<GetStockSalesResult> GetStockSales(GetStockSalesRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetStockSales(pRt.pRowID), pRt, ref pMsg);

            return _lst;
        }

        public List<GetStockSalesLstResult> GetStockSalesLst(GetStockSalesLstRt pRt, ref string pMsg) {
            var pXML = pRt.pWarehouseRidXML == null ? XElement.Parse("<DataSet/>") : XElement.Parse(Transform.ToXML(pRt.pWarehouseRidXML).InnerXml);

            var _lst = this.CRM_Get(_dc => _dc.GetStockSalesLst(
                pRt.pWarehouseRid,
                pRt.pRefNo,
                pRt.pSalesFromDt,
                pRt.pSalesToDt,
                pRt.pPickupFromDt,
                pRt.pPickupToDt,
                pRt.pSalesStatus,
                pRt.pRecipientAgentCodeIn,
                pRt.pAgentCodeIn,
                pRt.pDepartmentCode,
                pXML,
                pRt.pIsBorrowGoods,
                pRt.pLang,
                pRt.pStatus,
                pRt.pPageNum,
                pRt.pPageSize
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<SetStockSalesDtlResult> SetStockSalesDtl(SetStockSalesDtlRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetStockSalesDtlResult> _rtnLst = new List<SetStockSalesDtlResult>();
            try {
                var option = new TransactionOptions {
                    IsolationLevel = IsolationLevel.ReadCommitted,
                    Timeout = TimeSpan.FromSeconds(_TransactionScopeTimeOut)
                };

                using (var _ts = new TransactionScope(TransactionScopeOption.Required, option)) {
                    try {
                        using (InventoryDataContext _dc = new InventoryDataContext(crmConnectionString)) {
                            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                            XElement pXML = null;
                            string _pXMLStr = Transform.ToXML(pRt.pLst).InnerXml;
                            pXML = XElement.Parse(_pXMLStr);

                            _rtnLst = _dc.SetStockSalesDtl(pXML, pRt.bMainCompNo, pRt.pCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();

                            if (_rtnLst != null && _rtnLst.Count() > 0) {
                                long _RowID = _rtnLst.FirstOrDefault().RowID;
                                long _refRid = 0;
                                long _refTargetRid = 0;
                                decimal _totalPrice = 0;
                                List<GetStockSalesDtlResult> _recDtlList = _dc.GetStockSalesDtl(_RowID).ToList();

                                if (_recDtlList != null && _recDtlList.Count() > 0) {
                                    _refRid = _recDtlList.FirstOrDefault().wStockSalesRid;
                                }

                                if (_refRid > 0) {
                                    List<GetStockSalesDtlLstResult> _recList = _dc.GetStockSalesDtlLst(_refRid, "zh-TW").ToList();
                                    _refTargetRid = _recList.Select(s => s.wStockSalesRid).FirstOrDefault();
                                    _totalPrice = _recList.Sum(x => x.wTotalPriceHKD);

                                    if (_refTargetRid > 0) {
                                        List<GetStockSalesResult> _recOrgList = _dc.GetStockSales(_refTargetRid).ToList();
                                        if (_recOrgList != null && _recOrgList.Count() > 0) {
                                            GetStockSalesResult _rec = _recOrgList.FirstOrDefault();
                                            _rec.wSalesTotalPrice = _totalPrice;
                                            _rec.wUpdBy = pRt.pLst.FirstOrDefault().wUpdBy;
                                            _rec.RecordState = "U";
                                            List<GetStockSalesResult> _changeLst = new List<GetStockSalesResult>();
                                            _changeLst.Add(_rec);
                                            _pXMLStr = Transform.ToXML(_changeLst).InnerXml;
                                            pXML = XElement.Parse(_pXMLStr);
                                            List<SetStockSalesResult> _rtnChangeLst = _dc.SetStockSales(pXML, pRt.bMainCompNo, pRt.pCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                                        }
                                    }
                                }
                            }
                        }

                        if (pRt.pIsUnitTest == "Y" && AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {   // Unit Test
                            _ts.Dispose();
                            pMsg = "OK";
                        } else if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                            _ts.Complete();
                            pMsg = "OK";
                        }
                    } catch (Exception _ex) {
                        _ts.Dispose();
                        pMsg = _ex.Message;
                        AcsUtils.WriteEvtLog("", _ex);
                        throw new Exception(_ex.Message);
                    }
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetStockSalesDtlLstResult> GetStockSalesDtlLst(GetStockSalesDtlLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetStockSalesDtlLst(pRt.pStockSalesRid, pRt.pLangCd), pRt, ref pMsg);

            return _lst;
        }

        public List<GetStockSalesItemLstResult> GetStockSalesItemLst(GetStockSalesItemLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetStockSalesItemLst(
                pRt.pStockSalesDtlRid,
                pRt.pLang,
                pRt.pStatus,
                pRt.pPageNum,
                pRt.pPageSize
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetStockSalesItemLstByItemResult> GetStockSalesItemLstByItem(GetStockSalesItemLstByItemRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetStockSalesItemLstByItem(
                pRt.pWarehouseRid,
                pRt.pItemRid,
                pRt.pAgentCodeIn,
                pRt.pQty
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetStockSalesItemLstByAgentResult> GetStockSalesItemLstByAgent(GetStockSalesItemLstByAgentRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetStockSalesItemLstByAgent(
                pRt.pWarehouseRid,
                pRt.pAgentCodeIn
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetPurchaseByLotNoResult> GetPurchaseByLotNo(GetPurchaseByLotNoRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetPurchaseByLotNo(
                pRt.pLotNo,
                pRt.pLang
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetUsers_ByDeptResult> GetUsers_ByDept(GetUsers_ByDeptRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetUsers_ByDept(
                pRt.pDept,
                pRt.pStatus,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region Stock Inventory
        public List<GetStockInventoryLstResult> GetStockInventoryLst(GetStockInventoryLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetStockInventoryLst(
                pRt.pWarehouseRid,
                pRt.pItemRid,
                pRt.pCategoryRid,
                pRt.pAgentCodeIn,
                pRt.pLang,
                pRt.pStatus,
                pRt.pLotNo,
                pRt.pPageNum,
                pRt.pPageSize
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetStockInventorySummaryLstResult> GetStockInventorySummaryLst(GetStockInventorySummaryLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetStockInventorySummaryLst(
                pRt.pWarehouseRid,
                pRt.pItemRid,
                pRt.pCategoryRid,
                pRt.pAgentCodeIn,
                pRt.pLang,
                pRt.pStatus,
                pRt.pLotNo,
                pRt.pHadStockGoods,
                pRt.pPageNum,
                pRt.pPageSize
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetStockInventoryTotalLstResult> GetStockInventoryTotalLst(GetStockInventoryTotalLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetStockInventoryTotalLst(
                pRt.pWarehouseRid,
                pRt.pItemRid,
                pRt.pCategoryRid,
                pRt.pAgentCodeIn,
                pRt.pLang,
                pRt.pStatus,
                pRt.pLotNo,
                pRt.pHadStockGoods,
                pRt.pPageNum,
                pRt.pPageSize
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetPurchaseDtlLstByItemResult> GetPurchaseDtlLstByItem(GetPurchaseDtlLstByItemRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetPurchaseDtlLstByItem(
                pRt.pWarehouseRid,
                pRt.pPurchaseRid,
                pRt.pItemRid,
                pRt.pLang,
                pRt.pPageNum,
                pRt.pPageSize
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetStockAdjustmentDtlLstByItemResult> GetStockAdjustmentDtlLstByItem(GetStockAdjustmentDtlLstByItemRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetStockAdjustmentDtlLstByItem(
                pRt.pWarehouseRid,
                pRt.pPurchaseRid,
                pRt.pItemRid,
                pRt.pLang,
                pRt.pPageNum,
                pRt.pPageSize
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetStockMovementDtlLstByItemResult> GetStockMovementDtlLstByItem(GetStockMovementDtlLstByItemRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetStockMovementDtlLstByItem(
                pRt.pWarehouseRid,
                pRt.pItemRid,
                pRt.pLang,
                pRt.pPageNum,
                pRt.pPageSize
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetStockSalesDtlLstByItemResult> GetStockSalesDtlLstByItem(GetStockSalesDtlLstByItemRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetStockSalesDtlLstByItem(
                pRt.pWarehouseRid,
                pRt.pItemRid,
                pRt.pLang,
                pRt.pPageNum,
                pRt.pPageSize
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        public List<GetProcessLst_InventoryResult> GetProcessLst(GetProcessLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Get(_dc => _dc.GetProcessLst_Inventory(
                pRt.pScopeType,
                pRt.pProcessType
            ), pRt, ref pMsg);

            return _lst;
        }

        public void CheckIsStockEnough(long pRowID, string pType, ref bool? pResult) {
            try {
                using (var _dc = new InventoryDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _dc.CheckIsStockEnough(pRowID, pType, ref pResult);
                }
            } catch (Exception e) {
                AcsUtils.WriteEvtLog($"InventoryInfo.CheckIsStockEnough", e);
                throw new Exception(e.Message);
            }
        }
    }
}
