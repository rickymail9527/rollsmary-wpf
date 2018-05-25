using AcsFabric.Data.Helper;
using CRM.Data.DataContext.InventoryDataContext;
using CRM.Data.Helpers;
using CRM.Data.RequestModels.Inventory;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Transactions;
using System.Xml.Linq;

namespace CRM.Data.Infos.Inventory {
    public class InventoryInfo {
        private string _RollsmaryconnectionString = CRM.Data.Properties.Settings.Default.RollsMaryConnectionString;
        private string _RollsmaryRptConnectionString = CRM.Data.Properties.Settings.Default.RollsMaryRptConnectionString;

        private string _CRMconnectionString = CRM.Data.Properties.Settings.Default.CRMConnectionString;
        private string _CRMRptconnectionString = CRM.Data.Properties.Settings.Default.CRMRptConnectionString;
        private int _TransactionScopeTimeOut = 60;

        public List<GetItemLstResult> GetItemLst(GetItemLstRt pRt, ref string pMsg) {
            List<GetItemLstResult> _rtnList = new List<GetItemLstResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetItemLst(pRt.pName, pRt.pCategoryRid, pRt.pBarcode, pRt.pIsSerialItem, pRt.pStatus, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetItemLst", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetItemSerialLstResult> GetItemSerialLst(GetItemSerialLstRt pRt, ref string pMsg) {
            List<GetItemSerialLstResult> _rtnList = new List<GetItemSerialLstResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetItemSerialLst(pRt.pLang, pRt.pStatus, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetItemSerialLst", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetItemResult> GetItem(GetItemRt pRt, ref string pMsg) {
            List<GetItemResult> _rtnList = new List<GetItemResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetItem(pRt.pRowID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetItem", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetItemSerialResult> GetItemSerial(GetItemSerialRt pRt, ref string pMsg) {
            List<GetItemSerialResult> _rtnList = new List<GetItemSerialResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetItemSerial(pRt.pRowID, pRt.pLang).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetItemSerial", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<SetItemResult> SetItem(SetItemRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetItemResult> _rtnLst = new List<SetItemResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetItem(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<SetItemSerialResult> SetItemSerial(SetItemSerialRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetItemSerialResult> _rtnLst = new List<SetItemSerialResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetItemSerial(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetItemSerialLstByItemResult> GetItemSerialLstByItem(GetItemSerialLstByItemRt pRt, ref string pMsg) {
            List<GetItemSerialLstByItemResult> _rtnList = new List<GetItemSerialLstByItemResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetItemSerialLstByItem(pRt.pItemRid, pRt.pPurchaseRid, pRt.pLang, pRt.pStatus, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetItemSerialLstByItem", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetItemByKeyResult> GetItemByKey(GetItemByKeyRt pRt, ref string pMsg) {
            List<GetItemByKeyResult> _rtnList = new List<GetItemByKeyResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetItemByKey(pRt.pBarcode, pRt.pSerialNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetItemByKey", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetItemCategoryLstResult> GetItemCategoryLst(GetItemCategoryLstRt pRt, ref string pMsg) {
            List<GetItemCategoryLstResult> _rtnList = new List<GetItemCategoryLstResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetItemCategoryLst(pRt.pName, pRt.pStatus, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetItemCategroyLst", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetItemCategoryResult> GetItemCategory(GetItemCategoryRt pRt, ref string pMsg) {
            List<GetItemCategoryResult> _rtnList = new List<GetItemCategoryResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetItemCategory(pRt.pRowID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetItemCategory", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetItemCategoryResult> SetItemCategory(SetItemCategoryRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetItemCategoryResult> _rtnLst = new List<SetItemCategoryResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetItemCategory(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVendorLstResult> GetVendorLst(GetVendorLstRt pRt, ref string pMsg) {
            List<GetVendorLstResult> _rtnList = new List<GetVendorLstResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVendorLst(pRt.pName, pRt.pTel, pRt.pStatus, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVendorLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVendorResult> GetVendor(GetVendorRt pRt, ref string pMsg) {
            List<GetVendorResult> _rtnList = new List<GetVendorResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVendor(pRt.pRowID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVendor", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetVendorResult> SetVendor(SetVendorRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetVendorResult> _rtnLst = new List<SetVendorResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetVendor(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetWarehouseLstResult> GetWarehouseLst(GetWarehouseLstRt pRt, ref string pMsg) {
            List<GetWarehouseLstResult> _rtnList = new List<GetWarehouseLstResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string _pXMLStr;

                    XElement _warehouseRidXML = null;
                    if (pRt.pWarehouseRidXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pWarehouseRidXML).InnerXml;
                        _warehouseRidXML = XElement.Parse(_pXMLStr);
                    }

                    _rtnList = _dc.GetWarehouseLst(pRt.pRowID, pRt.pName, pRt.pDepartmentCode, pRt.pCounterRid, pRt.pIsDefault, _warehouseRidXML, pRt.pStatus, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetWarehouseLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetUsers_ByDeptResult> GetUsers_ByDept(GetUsers_ByDeptRt pRt, ref string pMsg) {
            List<GetUsers_ByDeptResult> _rtnList = null;
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetUsers_ByDept(pRt.pDept, pRt.pStatus, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUsers_ByDept", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetWarehouseResult> GetWarehouse(GetWarehouseRt pRt, ref string pMsg) {
            List<GetWarehouseResult> _rtnList = new List<GetWarehouseResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetWarehouse(pRt.pRowID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetWarehouse", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetWarehouseResult> SetWarehouse(SetWarehouseRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetWarehouseResult> _rtnLst = new List<SetWarehouseResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetWarehouse(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPurchaseLstResult> GetPurchaseLst(GetPurchaseLstRt pRt, ref string pMsg) {
            List<GetPurchaseLstResult> _rtnList = new List<GetPurchaseLstResult>();
            try {

                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    string _pXMLStr;
                    XElement _warehouseRidXML = null;
                    if (pRt.pWarehouseRidXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pWarehouseRidXML).InnerXml;
                        _warehouseRidXML = XElement.Parse(_pXMLStr);
                    }
                    _rtnList = _dc.GetPurchaseLst(pRt.pLotNo, pRt.pVendorRid, pRt.pWarehouseRid, pRt.pAgentCodeIn, pRt.pGuestCodeIn, pRt.pCategoryRid, pRt.pFromDt, pRt.pToDt,
                                                  pRt.pPurchaseStatus, pRt.pDepartmentCode, _warehouseRidXML, pRt.pLang, pRt.pStatus, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPurchaseLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPurchaseDtlLstResult> GetPurchaseDtlLst(GetPurchaseDtlLstRt pRt, ref string pMsg) {
            List<GetPurchaseDtlLstResult> _rtnList = new List<GetPurchaseDtlLstResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPurchaseDtlLst(pRt.pPurchaseRid, pRt.pLang, pRt.pStatus, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPurchaseDtlLst", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetPurchaseResult> GetPurchase(GetPurchaseRt pRt, ref string pMsg) {
            List<GetPurchaseResult> _rtnList = new List<GetPurchaseResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPurchase(pRt.pRowID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPurchase", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPurchaseDtlResult> GetPurchaseDtl(GetPurchaseDtlRt pRt, ref string pMsg) {
            List<GetPurchaseDtlResult> _rtnList = new List<GetPurchaseDtlResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPurchaseDtl(pRt.pPurchaseRid).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPurchaseDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetPurchaseResult> SetPurchase(SetPurchaseRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetPurchaseResult> _rtnLst = new List<SetPurchaseResult>();
            try {
                var option = new TransactionOptions {
                    IsolationLevel = IsolationLevel.ReadCommitted,
                    Timeout = TimeSpan.FromSeconds(_TransactionScopeTimeOut)
                };

                using (var _ts = new TransactionScope(TransactionScopeOption.Required, option)) {
                    try {
                        using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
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
                                        List<GetPurchaseDtlLstResult> _rtnDtlLst = _dc.GetPurchaseDtlLst(_hdr.RowID, "zh-TW", 'A', 1, 9999).ToList();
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
                                List<GetPurchaseResult> _hdrLst = _dc.GetPurchase(pRt.pLst.Select(s => s.RowID).FirstOrDefault()).ToList();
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
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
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
                        using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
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
                                    List<GetPurchaseDtlLstResult> _dtlList = _dc.GetPurchaseDtlLst(_refRid, "zh-TW", 'A', 1, 999999).ToList();
                                    if (_dtlList != null && _dtlList.Count() > 0) {
                                        _totalCost = _dtlList.Sum(x => x.wUnitCost * x.wQty * x.wCurrRate);
                                    }

                                    // Get Header
                                    List<GetPurchaseResult> _hdrList = _dc.GetPurchase(_refRid).ToList();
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
                                List<GetPurchaseResult> _hdrLst = _dc.GetPurchase(_refRid).ToList();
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

        public List<GetStockAdjustmentLstResult> GetStockAdjustmentLst(GetStockAdjustmentLstRt pRt, ref string pMsg) {
            List<GetStockAdjustmentLstResult> _rtnList = new List<GetStockAdjustmentLstResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string _pXMLStr;
                    XElement _warehouseRidXML = null;
                    if (pRt.pWarehouseRidXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pWarehouseRidXML).InnerXml;
                        _warehouseRidXML = XElement.Parse(_pXMLStr);
                    }

                    _rtnList = _dc.GetStockAdjustmentLst(pRt.pWarehouseRid, pRt.pAdjustFromDt, pRt.pAdjustToDt, pRt.pAdjustmentStatus, pRt.pAgentCodeIn, pRt.pDepartmentCode, _warehouseRidXML, pRt.pLang, pRt.pStatus, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetStockAdjustmentLst", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetStockAdjustmentItemResult> GetStockAdjustmentItem(GetStockAdjustmentItemRt pRt, ref string pMsg) {
            List<GetStockAdjustmentItemResult> _rtnList = new List<GetStockAdjustmentItemResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetStockAdjustmentItem(pRt.pRowID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetStockAdjustmentItem", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetStockAdjustmentResult> GetStockAdjustment(GetStockAdjustmentRt pRt, ref string pMsg) {
            List<GetStockAdjustmentResult> _rtnList = new List<GetStockAdjustmentResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetStockAdjustment(pRt.pRowID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetStockAdjustment", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetStockAdjustmentDtlLstResult> GetStockAdjustmentDtlLst(GetStockAdjustmentDtlLstRt pRt, ref string pMsg) {
            List<GetStockAdjustmentDtlLstResult> _rtnList = new List<GetStockAdjustmentDtlLstResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetStockAdjustmentDtlLst(pRt.pStockAdjustmentRid, pRt.pLang, pRt.pStatus, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetStockAdjustmentDtlLst", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetStockAdjustmentDtlResult> GetStockAdjustmentDtl(GetStockAdjustmentDtlRt pRt, ref string pMsg) {
            List<GetStockAdjustmentDtlResult> _rtnList = new List<GetStockAdjustmentDtlResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetStockAdjustmentDtl(pRt.pRowID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetStockAdjustmentDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<SetStockAdjustmentResult> SetStockAdjustment(SetStockAdjustmentRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetStockAdjustmentResult> _rtnLst = new List<SetStockAdjustmentResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetStockAdjustment(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<SetStockAdjustmentDtlResult> SetStockAdjustmentDtl(SetStockAdjustmentDtlRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetStockAdjustmentDtlResult> _rtnLst = new List<SetStockAdjustmentDtlResult>();
            try {
                var option = new TransactionOptions {
                    IsolationLevel = IsolationLevel.ReadCommitted,
                    Timeout = TimeSpan.FromSeconds(_TransactionScopeTimeOut)
                };
                using (var _ts = new TransactionScope(TransactionScopeOption.Required, option)) {
                    try {
                        using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                            XElement pXML = null;
                            string _pXMLStr = Transform.ToXML(pRt.pLst).InnerXml;
                            pXML = XElement.Parse(_pXMLStr);
                            _rtnLst = _dc.SetStockAdjustmentDtl(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();

                            // Get and Update Top Level
                            if (_rtnLst != null && _rtnLst.Count() > 0) {
                                List<GetStockAdjustmentResult> _topLvlList = _dc.GetStockAdjustment(pRt.pLst.FirstOrDefault().wStockAdjustmentRid).ToList();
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
        public List<SetStockAdjustmentItemResult> SetStockAdjustmentItem(SetStockAdjustmentItemRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetStockAdjustmentItemResult> _rtnLst = new List<SetStockAdjustmentItemResult>();

            try {
                var option = new TransactionOptions {
                    IsolationLevel = IsolationLevel.ReadCommitted,
                    Timeout = TimeSpan.FromSeconds(_TransactionScopeTimeOut)
                };

                using (var _ts = new TransactionScope(TransactionScopeOption.Required, option)) {
                    try {
                        using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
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
        public List<GetStockAdjustmentItemLstResult> GetStockAdjustmentItemLst(GetStockAdjustmentItemLstRt pRt, ref string pMsg) {
            List<GetStockAdjustmentItemLstResult> _rtnList = new List<GetStockAdjustmentItemLstResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetStockAdjustmentItemLst(pRt.pStockAdjustmentDtlRid, pRt.pLang, pRt.pStatus, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetStockAdjustmentItemLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetProcessLst_InventoryResult> GetProcessLst(GetProcessLstRt pRt, ref string pMsg) {
            List<GetProcessLst_InventoryResult> _rtnList = new List<GetProcessLst_InventoryResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetProcessLst_Inventory(pRt.pScopeType, pRt.pProcessType).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetProcessLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetStockSalesResult> GetStockSales(GetStockSalesRt pRt, ref string pMsg) {
            List<GetStockSalesResult> _rtnList = new List<GetStockSalesResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetStockSales(pRt.pRowID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetStockSales", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetStockSalesDtlResult> GetStockSalesDtl(GetStockSalesDtlRt pRt, ref string pMsg) {
            List<GetStockSalesDtlResult> _rtnList = new List<GetStockSalesDtlResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetStockSalesDtl(pRt.pRowID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetStockSalesDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetStockSalesDtlLstResult> GetStockSalesDtlLst(GetStockSalesDtlLstRt pRt, ref string pMsg) {
            List<GetStockSalesDtlLstResult> _rtnList = new List<GetStockSalesDtlLstResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetStockSalesDtlLst(pRt.pStockSalesRid, pRt.pLang, pRt.pStatus, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetStockSalesDtlLst", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetStockSalesItemResult> GetStockSalesItem(GetStockSalesItemRt pRt, ref string pMsg) {
            List<GetStockSalesItemResult> _rtnList = new List<GetStockSalesItemResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetStockSalesItem(pRt.pRowID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetStockSalesItem", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetStockSalesItemLstResult> GetStockSalesItemLst(GetStockSalesItemLstRt pRt, ref string pMsg) {
            List<GetStockSalesItemLstResult> _rtnList = new List<GetStockSalesItemLstResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetStockSalesItemLst(pRt.pStockSalesDtlRid, pRt.pLang, pRt.pStatus, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetStockSalesItemLst", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetStockSalesItemLstByItemResult> GetStockSalesItemLstByItem(GetStockSalesItemLstByItemRt pRt, ref string pMsg) {
            List<GetStockSalesItemLstByItemResult> _rtnList = new List<GetStockSalesItemLstByItemResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetStockSalesItemLstByItem(pRt.pWarehouseRid, pRt.pItemRid, pRt.pAgentCodeIn, pRt.pQty).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetStockSalesItemLstByItem", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetStockSalesItemLstByAgentResult> GetStockSalesItemLstByAgent(GetStockSalesItemLstByAgentRt pRt, ref string pMsg) {
            List<GetStockSalesItemLstByAgentResult> _rtnList = new List<GetStockSalesItemLstByAgentResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetStockSalesItemLstByAgent(pRt.pWarehouseRid, pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetStockSalesItemLstByAgent", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetStockSalesLstResult> GetStockSalesLst(GetStockSalesLstRt pRt, ref string pMsg) {
            List<GetStockSalesLstResult> _rtnList = new List<GetStockSalesLstResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string _pXMLStr;
                    XElement _warehouseRidXML = null;
                    if (pRt.pWarehouseRidXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pWarehouseRidXML).InnerXml;
                        _warehouseRidXML = XElement.Parse(_pXMLStr);
                    }

                    _rtnList = _dc.GetStockSalesLst(pRt.pWarehouseRid, pRt.pRefNo, pRt.pSalesFromDt, pRt.pSalesToDt, pRt.pSalesStatus, pRt.pAgentCodeIn, pRt.pDepartmentCode, _warehouseRidXML, pRt.pLang, pRt.pStatus, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetStockSalesLst", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<SetStockSalesResult> SetStockSales(SetStockSalesRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetStockSalesResult> _rtnLst = new List<SetStockSalesResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetStockSales(pXML, pRt.bMainCompNo, pRt.pCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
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
                        using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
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
                                    List<GetStockSalesDtlLstResult> _recList = _dc.GetStockSalesDtlLst(_refRid, "zh-TW", 'A', 1, 999999).ToList();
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
        public List<SetStockSalesItemResult> SetStockSalesItem(SetStockSalesItemRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetStockSalesItemResult> _rtnLst = new List<SetStockSalesItemResult>();
            try {
                var option = new TransactionOptions {
                    IsolationLevel = IsolationLevel.ReadCommitted,
                    Timeout = TimeSpan.FromSeconds(_TransactionScopeTimeOut)
                };
                using (var _ts = new TransactionScope(TransactionScopeOption.Required, option)) {
                    try {
                        using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                            XElement pXML = null;
                            string _pXMLStr = "";
                            long _itemRid = pRt.pLst.FirstOrDefault().wCrtBy;                   // using wCrtBy for Item Rid
                            long _salesRid = 0;
                            long _warehouseRid = pRt.pLst.FirstOrDefault().wPurchaseRid;        // using wPurchaseRid for Warehouse Rid
                            string _agentCodeIn = pRt.pAgentCodeIn;
                            if (pRt.pLst.FirstOrDefault().RowID == -999 && pRt.pLst.FirstOrDefault().RecordState == "D") {    // Special Handle for process to generate Item Lot No
                                List<GetStockSalesDtlResult> _dtlLst = _dc.GetStockSalesDtl(pRt.pLst.FirstOrDefault().wStockSalesDtlRid).ToList();

                                if (_dtlLst != null && _dtlLst.Count() > 0) {
                                    _salesRid = _dtlLst.FirstOrDefault().wStockSalesRid;
                                    List<GetStockSalesItemResult> _chgLst = new List<GetStockSalesItemResult>();
                                    List<GetStockSalesItemLstResult> _itemLst = _dc.GetStockSalesItemLst(pRt.pLst.FirstOrDefault().wStockSalesDtlRid, "zh-TW", 'A', 1, 99999).ToList();

                                    // Remove Old Item Lot No
                                    foreach (GetStockSalesItemLstResult _result in _itemLst) {
                                        _chgLst.Add(new GetStockSalesItemResult() {
                                            RowID = _result.RowID,
                                            wStockSalesDtlRid = pRt.pLst.FirstOrDefault().wStockSalesDtlRid,
                                            wQty = _result.wQty,
                                            wUnitCostHKD = _result.wUnitCostHKD,
                                            wStatus = _result.wStatus,
                                            wCrtDt = _result.wCrtDt,
                                            wCrtBy = _result.wCrtBy,
                                            wUpdBy = pRt.pLst.FirstOrDefault().wUpdBy,
                                            wUpdDt = _result.wUpdDt,
                                            RecordState = "D"
                                        });
                                    }
                                    // Add New Item Lot No
                                    if (pRt.pLst.FirstOrDefault().wQty > 0) {
                                        int _qty = pRt.pLst.FirstOrDefault().wQty;
                                        List<GetStockSalesItemLstByItemResult> _newLst = _dc.GetStockSalesItemLstByItem(_warehouseRid, _itemRid, _agentCodeIn, _qty).ToList();
                                        if (_newLst != null && _newLst.Count() > 0) {
                                            foreach (GetStockSalesItemLstByItemResult _result in _newLst) {
                                                _chgLst.Add(new GetStockSalesItemResult() {
                                                    RowID = _result.RowID,
                                                    wStockSalesDtlRid = pRt.pLst.FirstOrDefault().wStockSalesDtlRid,
                                                    wPurchaseRid = _result.wPurchaseRid,
                                                    wQty = _result.wQty,
                                                    wUnitCostHKD = _result.wCost,
                                                    wStatus = 'A',
                                                    wCrtBy = pRt.pLst.FirstOrDefault().wUpdBy,
                                                    wCrtDt = default(DateTime),
                                                    wUpdBy = pRt.pLst.FirstOrDefault().wUpdBy,
                                                    wUpdDt = default(DateTime),
                                                    RecordState = "I"
                                                });
                                            }
                                        }
                                    }
                                    _pXMLStr = Transform.ToXML(_chgLst).InnerXml;
                                }
                            } else {
                                _pXMLStr = Transform.ToXML(pRt.pLst).InnerXml;
                            }
                            pXML = XElement.Parse(_pXMLStr);
                            _rtnLst = _dc.SetStockSalesItem(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();

                            if (_rtnLst != null && _rtnLst.Count() > 0) {
                                long _RowID = _rtnLst.FirstOrDefault().RowID;
                                long _refDtlRid = 0;
                                decimal _totalCost = 0;
                                int _totalQty = 0;
                                List<GetStockSalesItemResult> _recItemList = _dc.GetStockSalesItem(_RowID).ToList();
                                if (_recItemList != null && _recItemList.Count() > 0) {
                                    _refDtlRid = _recItemList.FirstOrDefault().wStockSalesDtlRid;
                                }
                                if (_refDtlRid > 0) {
                                    List<GetStockSalesItemLstResult> _recList = _dc.GetStockSalesItemLst(_refDtlRid, "zh-TW", 'A', 1, 999999).ToList();
                                    if (_recList != null && _recList.Count() > 0) {
                                        _totalCost = _recList.Sum(x => x.wUnitCostHKD * x.wQty);
                                        _totalQty = _recList.Sum(x => x.wQty);
                                    }
                                    if (pRt.pLst.FirstOrDefault().wStockSalesDtlRid > 0) {
                                        List<GetStockSalesDtlResult> _recOrgList = _dc.GetStockSalesDtl(pRt.pLst.FirstOrDefault().wStockSalesDtlRid).ToList();
                                        if (_recOrgList != null && _recOrgList.Count() > 0) {
                                            GetStockSalesDtlResult _rec = _recOrgList.FirstOrDefault();
                                            _rec.wItemRid = _itemRid;
                                            _rec.wTotalCostHKD = _totalCost;
                                            _rec.wQty = _totalQty;
                                            _rec.wUpdBy = pRt.pLst.FirstOrDefault().wUpdBy;
                                            _rec.RecordState = "U";
                                            List<GetStockSalesDtlResult> _changeLst = new List<GetStockSalesDtlResult>();
                                            _changeLst.Add(_rec);
                                            _pXMLStr = Transform.ToXML(_changeLst).InnerXml;
                                            pXML = XElement.Parse(_pXMLStr);

                                            // Update StockSalesDtl
                                            List<SetStockSalesDtlResult> _rtnChangeLst = _dc.SetStockSalesDtl(pXML, pRt.bMainCompNo, pRt.pCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                                            if (_rtnChangeLst != null && _rtnChangeLst.Count() > 0) {
                                                List<GetStockSalesResult> _hdrLst = _dc.GetStockSales(_salesRid).ToList();
                                                GetStockSalesResult _hdrRec = _hdrLst.FirstOrDefault();
                                                _hdrRec.wOutWarehouseRid = _warehouseRid;
                                                _hdrRec.wUpdBy = pRt.pLst.FirstOrDefault().wUpdBy;
                                                _hdrRec.RecordState = "U";

                                                List<GetStockSalesResult> _changeHdrLst = new List<GetStockSalesResult>();
                                                _changeHdrLst.Add(_hdrRec);
                                                _pXMLStr = Transform.ToXML(_changeHdrLst).InnerXml;
                                                pXML = XElement.Parse(_pXMLStr);
                                                // Update StockSales
                                                List<SetStockSalesResult> _rtnChangeHdrLst = _dc.SetStockSales(pXML, pRt.bMainCompNo, pRt.pCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();

                                            }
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
                        using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                            XElement pXML = null;
                            string _pXMLStr = Transform.ToXML(pRt.pLst).InnerXml;
                            pXML = XElement.Parse(_pXMLStr);
                            _rtnLst = _dc.SetStockSales(pXML, pRt.bMainCompNo, pRt.pCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                            if (_rtnLst != null && _rtnLst.Count() > 0) {
                                long _hdrRid = _rtnLst.FirstOrDefault().RowID;
                                long _dtlRid = 0;
                                long _tempRid = 0;

                                // Details List
                                List<GetStockSalesDtlResult> _dtlLst = new List<GetStockSalesDtlResult>();
                                if (pRt.pDtlLst != null && pRt.pDtlLst.Count > 0) {
                                    pRt.pDtlLst.Where(x => x.RecordState == "I").ToList().ForEach(fe => fe.wStockSalesRid = _hdrRid);
                                    foreach (GetStockSalesDtlLstResult _dtl in pRt.pDtlLst.ToList()) {
                                        _tempRid = _dtl.TempRowID;
                                        //_tempRid = _dtl.wStockSalesRid;
                                        GetStockSalesDtlResult _dtlRec = new GetStockSalesDtlResult() {
                                            RecordState = _dtl.RecordState,
                                            RowID = _dtl.RecordState == "I" ? 0 : _dtl.RowID,
                                            wStockSalesRid = _hdrRid,
                                            wItemRid = _dtl.wItemRid,
                                            wTotalCostHKD = _dtl.wTotalCostHKD,
                                            wTotalPriceHKD = _dtl.wTotalPriceHKD,
                                            wUnitPriceHKD = _dtl.wUnitPriceHKD,
                                            wQty = _dtl.wQty,
                                            wStatus = _dtl.wStatus,
                                            wCrtBy = _dtl.wCrtBy,
                                            wCrtDt = _dtl.wCrtDt,
                                            wUpdBy = _dtl.wUpdBy,
                                            wUpdDt = _dtl.wUpdDt
                                        };
                                        _dtlLst = new List<GetStockSalesDtlResult>();
                                        _dtlLst.Add(_dtlRec);
                                        _pXMLStr = Transform.ToXML(_dtlLst).InnerXml;
                                        pXML = XElement.Parse(_pXMLStr);
                                        _rtnDtlLst = _dc.SetStockSalesDtl(pXML, pRt.bMainCompNo, pRt.pCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();


                                        // If detail is deleted, items also be deleted
                                        List<GetStockSalesItemResult> _itemLst = new List<GetStockSalesItemResult>();
                                        if (_dtl.RecordState == "D") {
                                            List<GetStockSalesItemLstResult> _delLst = new List<GetStockSalesItemLstResult>();
                                            List<GetStockSalesItemResult> _deleteLst = new List<GetStockSalesItemResult>();
                                            _delLst = _dc.GetStockSalesItemLst(_rtnDtlLst.FirstOrDefault().RowID, "zh-TW", 'A', 1, int.MaxValue).ToList();

                                            foreach (GetStockSalesItemLstResult _result in _delLst) {
                                                _deleteLst.Add(new GetStockSalesItemResult() {
                                                    RowID = _result.RowID,
                                                    wStockSalesDtlRid = _result.wStockSalesDtlRid,
                                                    wQty = _result.wQty,
                                                    wUnitCostHKD = _result.wUnitCostHKD,
                                                    wStatus = _result.wStatus,
                                                    wCrtDt = _result.wCrtDt,
                                                    wCrtBy = _result.wCrtBy,
                                                    wUpdBy = pRt.pDtlLst.FirstOrDefault().wUpdBy,
                                                    wUpdDt = pRt.pDtlLst.FirstOrDefault().wUpdDt,
                                                    RecordState = "D"
                                                });
                                            }
                                            _pXMLStr = Transform.ToXML(_deleteLst).InnerXml;
                                            pXML = XElement.Parse(_pXMLStr);
                                            _rtnItemLst = _dc.SetStockSalesItem(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();

                                        } else if (_dtl.RecordState == "U") {
                                            _dtlRid = _rtnDtlLst.FirstOrDefault().RowID;

                                            // Remove the Old records first
                                            List<GetStockSalesItemLstResult> _delLst = new List<GetStockSalesItemLstResult>();
                                            List<GetStockSalesItemResult> _deleteLst = new List<GetStockSalesItemResult>();
                                            _delLst = _dc.GetStockSalesItemLst(_dtlRid, "zh-TW", 'A', 1, int.MaxValue).ToList();

                                            foreach (GetStockSalesItemLstResult _result in _delLst) {
                                                _deleteLst.Add(new GetStockSalesItemResult() {
                                                    RowID = _result.RowID,
                                                    wStockSalesDtlRid = _result.wStockSalesDtlRid,
                                                    wQty = _result.wQty,
                                                    wUnitCostHKD = _result.wUnitCostHKD,
                                                    wStatus = _result.wStatus,
                                                    wCrtDt = _result.wCrtDt,
                                                    wCrtBy = _result.wCrtBy,
                                                    wUpdBy = pRt.pDtlLst.FirstOrDefault().wUpdBy,
                                                    wUpdDt = pRt.pDtlLst.FirstOrDefault().wUpdDt,
                                                    RecordState = "D"
                                                });
                                            }
                                            _pXMLStr = Transform.ToXML(_deleteLst).InnerXml;
                                            pXML = XElement.Parse(_pXMLStr);
                                            _rtnItemLst = _dc.SetStockSalesItem(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();

                                            // Insert New Items List
                                            if (pRt.pItemLst != null && pRt.pItemLst.Where(x => x.wStockSalesDtlRid == _dtlRid).Count() > 0) {
                                                foreach (GetStockSalesItemLstResult _item in pRt.pItemLst.Where(x => x.wStockSalesDtlRid == _dtlRid).ToList()) {
                                                    GetStockSalesItemResult _itemRec = new GetStockSalesItemResult() {
                                                        RecordState = "I",
                                                        RowID = 0,
                                                        wStockSalesDtlRid = _dtlRid,
                                                        wPurchaseRid = _item.wPurchaseRid,
                                                        wUnitCostHKD = _item.wUnitCostHKD,
                                                        wQty = _item.wQty,
                                                        wCrtBy = _item.wCrtBy,
                                                        wCrtDt = _item.wCrtDt,
                                                        wUpdBy = _item.wUpdBy,
                                                        wUpdDt = _item.wUpdDt,
                                                        wStatus = _item.wStatus
                                                    };
                                                    _itemLst = new List<GetStockSalesItemResult>();
                                                    _itemLst.Add(_itemRec);
                                                    _pXMLStr = Transform.ToXML(_itemLst).InnerXml;
                                                    pXML = XElement.Parse(_pXMLStr);
                                                    _rtnItemLst = _dc.SetStockSalesItem(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                                                }
                                            }

                                            // New Items
                                        } else if (_dtl.RecordState == "I") {
                                            if (pRt.pItemLst != null && _rtnDtlLst != null && _rtnDtlLst.Count() > 0) {
                                                _dtlRid = _rtnDtlLst.FirstOrDefault().RowID;
                                                if (pRt.pItemLst.Where(x => x.wStockSalesDtlRid == _tempRid).Count() > 0) {
                                                    foreach (GetStockSalesItemLstResult _item in pRt.pItemLst.Where(x => x.wStockSalesDtlRid == _tempRid).ToList()) {
                                                        GetStockSalesItemResult _itemRec = new GetStockSalesItemResult() {
                                                            RecordState = _item.RecordState,
                                                            RowID = _item.RecordState == "I" ? 0 : _item.RowID,
                                                            wStockSalesDtlRid = _dtlRid,
                                                            wPurchaseRid = _item.wPurchaseRid,
                                                            wUnitCostHKD = _item.wUnitCostHKD,
                                                            wQty = _item.wQty,
                                                            wCrtBy = _item.wCrtBy,
                                                            wCrtDt = _item.wCrtDt,
                                                            wUpdBy = _item.wUpdBy,
                                                            wUpdDt = _item.wUpdDt,
                                                            wStatus = _item.wStatus
                                                        };
                                                        _itemLst = new List<GetStockSalesItemResult>();
                                                        _itemLst.Add(_itemRec);
                                                        _pXMLStr = Transform.ToXML(_itemLst).InnerXml;
                                                        pXML = XElement.Parse(_pXMLStr);
                                                        _rtnItemLst = _dc.SetStockSalesItem(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }

                                // Recal Stock Invenotry
                                List<GetStockSalesResult> _hdr = _dc.GetStockSales(_hdrRid).ToList();
                                if (_hdr != null && _hdr.Count() > 0) {
                                    _hdr.ForEach(fe => fe.wUpdDt = DateTime.Now);
                                    _hdr.ForEach(fe => fe.RecordState = "U");
                                    _pXMLStr = Transform.ToXML(_hdr).InnerXml;
                                    pXML = XElement.Parse(_pXMLStr);

                                    var _hdrRtn = _dc.SetStockSales(pXML, pRt.bMainCompNo, pRt.pCompNo, 0, "", ref pErrCode, ref pMsg).ToList();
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
                        using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                            XElement pXML = null;
                            string _pXMLStr = Transform.ToXML(pRt.pLst).InnerXml;
                            pXML = XElement.Parse(_pXMLStr);
                            _rtnLst = _dc.SetStockMovement(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                            if (_rtnLst != null && _rtnLst.Count() > 0) {
                                long _hdrRid = _rtnLst.FirstOrDefault().RowID;
                                long _dtlRid = 0;
                                long _tempRid = 0;
                                long _updBy = 0;

                                _updBy = pRt.pLst.Select(s => s.wUpdBy).FirstOrDefault();
                                // Details List
                                List<GetStockMovementDtlResult> _dtlLst = new List<GetStockMovementDtlResult>();
                                if (pRt.pDtlLst != null && pRt.pDtlLst.Count > 0) {
                                    pRt.pDtlLst.Where(x => x.RecordState == "I").ToList().ForEach(fe => fe.wStockMovementRid = _hdrRid);
                                    foreach (GetStockMovementDtlLstResult _dtl in pRt.pDtlLst.ToList()) {
                                        _tempRid = _dtl.TempRowID;
                                        //_tempRid = _dtl.wStockSalesRid;
                                        GetStockMovementDtlResult _dtlRec = new GetStockMovementDtlResult() {
                                            RecordState = _dtl.RecordState,
                                            RowID = _dtl.RecordState == "I" ? 0 : _dtl.RowID,
                                            wStockMovementRid = _hdrRid,
                                            wSalesType = _dtl.wSalesType,
                                            wAgentCodeIn = _dtl.wAgentCodeIn,
                                            wItemRid = _dtl.wItemRid,
                                            wTotalCostHKD = _dtl.wTotalCostHKD,
                                            wItemQty = _dtl.wItemQty,
                                            wStatus = _dtl.wStatus,
                                            wCrtBy = _dtl.RecordState == "I" ? _updBy : _dtl.wCrtBy,
                                            wCrtDt = _dtl.wCrtDt,
                                            wUpdBy = _updBy,
                                            wUpdDt = _dtl.wUpdDt
                                        };
                                        _dtlLst = new List<GetStockMovementDtlResult>();
                                        _dtlLst.Add(_dtlRec);
                                        _pXMLStr = Transform.ToXML(_dtlLst).InnerXml;
                                        pXML = XElement.Parse(_pXMLStr);
                                        _rtnDtlLst = _dc.SetStockMovementDtl(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();


                                        // If detail is deleted, items also be deleted
                                        List<GetStockMovementItemResult> _itemLst = new List<GetStockMovementItemResult>();
                                        if (_dtl.RecordState == "D") {
                                            List<GetStockMovementItemLstResult> _delLst = new List<GetStockMovementItemLstResult>();
                                            List<GetStockMovementItemResult> _deleteLst = new List<GetStockMovementItemResult>();
                                            _delLst = _dc.GetStockMovementItemLst(_rtnDtlLst.FirstOrDefault().RowID, "zh-TW", 'A', 1, int.MaxValue).ToList();

                                            foreach (GetStockMovementItemLstResult _result in _delLst) {
                                                _deleteLst.Add(new GetStockMovementItemResult() {
                                                    RowID = _result.RowID,
                                                    wStockMovementDtlRid = _result.wStockMovementDtlRid,
                                                    wPurchaseRid = _result.wPurchaseRid,
                                                    wQty = _result.wQty,
                                                    wUnitCostHKD = _result.wUnitCostHKD,
                                                    wStatus = _result.wStatus,
                                                    wCrtDt = _result.wCrtDt,
                                                    wCrtBy = _result.wCrtBy,
                                                    wUpdBy = _updBy,
                                                    wUpdDt = pRt.pDtlLst.FirstOrDefault().wUpdDt,
                                                    RecordState = "D"
                                                });
                                            }
                                            _pXMLStr = Transform.ToXML(_deleteLst).InnerXml;
                                            pXML = XElement.Parse(_pXMLStr);
                                            _rtnItemLst = _dc.SetStockMovementItem(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();

                                        } else if (_dtl.RecordState == "U") {
                                            _dtlRid = _rtnDtlLst.FirstOrDefault().RowID;

                                            // Remove the Old records first
                                            List<GetStockMovementItemLstResult> _delLst = new List<GetStockMovementItemLstResult>();
                                            List<GetStockMovementItemResult> _deleteLst = new List<GetStockMovementItemResult>();
                                            _delLst = _dc.GetStockMovementItemLst(_dtlRid, "zh-TW", 'A', 1, int.MaxValue).ToList();

                                            foreach (GetStockMovementItemLstResult _result in _delLst) {
                                                _deleteLst.Add(new GetStockMovementItemResult() {
                                                    RowID = _result.RowID,
                                                    wStockMovementDtlRid = _result.wStockMovementDtlRid,
                                                    wPurchaseRid = _result.wPurchaseRid,
                                                    wQty = _result.wQty,
                                                    wUnitCostHKD = _result.wUnitCostHKD,
                                                    wStatus = _result.wStatus,
                                                    wCrtDt = _result.wCrtDt,
                                                    wCrtBy = _result.wCrtBy,
                                                    wUpdBy = _updBy,
                                                    wUpdDt = pRt.pDtlLst.FirstOrDefault().wUpdDt,
                                                    RecordState = "D"
                                                });
                                            }
                                            _pXMLStr = Transform.ToXML(_deleteLst).InnerXml;
                                            pXML = XElement.Parse(_pXMLStr);
                                            _rtnItemLst = _dc.SetStockMovementItem(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();

                                            // Insert New Items List
                                            if (pRt.pItemLst != null && pRt.pItemLst.Where(x => x.wStockMovementDtlRid == _dtlRid).Count() > 0) {
                                                foreach (GetStockMovementItemLstResult _item in pRt.pItemLst.Where(x => x.wStockMovementDtlRid == _dtlRid).ToList()) {
                                                    GetStockMovementItemResult _itemRec = new GetStockMovementItemResult() {
                                                        RecordState = "I",
                                                        RowID = 0,
                                                        wStockMovementDtlRid = _dtlRid,
                                                        wPurchaseRid = _item.wPurchaseRid,
                                                        wUnitCostHKD = _item.wUnitCostHKD,
                                                        wQty = _item.wQty,
                                                        wCrtBy = _item.wCrtBy,
                                                        wCrtDt = _item.wCrtDt,
                                                        wUpdBy = _updBy,
                                                        wUpdDt = _item.wUpdDt,
                                                        wStatus = _item.wStatus
                                                    };
                                                    _itemLst = new List<GetStockMovementItemResult>();
                                                    _itemLst.Add(_itemRec);
                                                    _pXMLStr = Transform.ToXML(_itemLst).InnerXml;
                                                    pXML = XElement.Parse(_pXMLStr);
                                                    _rtnItemLst = _dc.SetStockMovementItem(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                                                }
                                            }

                                            // New Items
                                        } else if (_dtl.RecordState == "I") {
                                            if (pRt.pItemLst != null && _rtnDtlLst != null && _rtnDtlLst.Count() > 0) {
                                                _dtlRid = _rtnDtlLst.FirstOrDefault().RowID;
                                                if (pRt.pItemLst.Where(x => x.wStockMovementDtlRid == _tempRid).Count() > 0) {
                                                    foreach (GetStockMovementItemLstResult _item in pRt.pItemLst.Where(x => x.wStockMovementDtlRid == _tempRid).ToList()) {
                                                        GetStockMovementItemResult _itemRec = new GetStockMovementItemResult() {
                                                            RecordState = _item.RecordState,
                                                            RowID = _item.RecordState == "I" ? 0 : _item.RowID,
                                                            wStockMovementDtlRid = _dtlRid,
                                                            wPurchaseRid = _item.wPurchaseRid,
                                                            wUnitCostHKD = _item.wUnitCostHKD,
                                                            wQty = _item.wQty,
                                                            wCrtBy = _item.wCrtBy,
                                                            wCrtDt = _item.wCrtDt,
                                                            wUpdBy = _updBy,
                                                            wUpdDt = _item.wUpdDt,
                                                            wStatus = _item.wStatus
                                                        };
                                                        _itemLst = new List<GetStockMovementItemResult>();
                                                        _itemLst.Add(_itemRec);
                                                        _pXMLStr = Transform.ToXML(_itemLst).InnerXml;
                                                        pXML = XElement.Parse(_pXMLStr);
                                                        _rtnItemLst = _dc.SetStockMovementItem(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }

                                // Recal Stock Invenotry
                                List<GetStockMovementResult> _hdr = _dc.GetStockMovement(_hdrRid).ToList();
                                if (_hdr != null && _hdr.Count() > 0) {
                                    _hdr.ForEach(fe => fe.wUpdDt = DateTime.Now);
                                    _hdr.ForEach(fe => fe.RecordState = "U");
                                    _pXMLStr = Transform.ToXML(_hdr).InnerXml;
                                    pXML = XElement.Parse(_pXMLStr);

                                    var _hdrRtn = _dc.SetStockMovement(pXML, pRt.bMainCompNo, 0, "", ref pErrCode, ref pMsg).ToList();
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
                        using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                            XElement pXML = null;
                            string _pXMLStr = Transform.ToXML(pRt.pLst).InnerXml;
                            pXML = XElement.Parse(_pXMLStr);
                            _rtnLst = _dc.SetStockAdjustment(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                            if (_rtnLst != null && _rtnLst.Count() > 0) {
                                long _hdrRid = _rtnLst.FirstOrDefault().RowID;
                                long _dtlRid = 0;
                                long _tempRid = 0;
                                long _updBy = 0;

                                _updBy = pRt.pLst.Select(s => s.wUpdBy).FirstOrDefault();
                                // Details List
                                List<GetStockAdjustmentDtlResult> _dtlLst = new List<GetStockAdjustmentDtlResult>();
                                if (pRt.pDtlLst != null && pRt.pDtlLst.Count > 0) {
                                    pRt.pDtlLst.Where(x => x.RecordState == "I").ToList().ForEach(fe => fe.wStockAdjustmentRid = _hdrRid);
                                    foreach (GetStockAdjustmentDtlLstResult _dtl in pRt.pDtlLst.ToList()) {
                                        _tempRid = _dtl.TempRowID;
                                        //_tempRid = _dtl.wStockSalesRid;
                                        GetStockAdjustmentDtlResult _dtlRec = new GetStockAdjustmentDtlResult() {
                                            RecordState = _dtl.RecordState,
                                            RowID = _dtl.RecordState == "I" ? 0 : _dtl.RowID,
                                            wStockAdjustmentRid = _hdrRid,
                                            wItemRid = _dtl.wItemRid,
                                            wTotalCostHKD = _dtl.wTotalCostHKD,
                                            wItemQty = _dtl.wItemQty,
                                            wStatus = _dtl.wStatus,
                                            wCrtBy = _dtl.RecordState == "I" ? _updBy : _dtl.wCrtBy,
                                            wCrtDt = _dtl.wCrtDt,
                                            wUpdBy = _updBy,
                                            wUpdDt = _dtl.wUpdDt
                                        };
                                        _dtlLst = new List<GetStockAdjustmentDtlResult>();
                                        _dtlLst.Add(_dtlRec);
                                        _pXMLStr = Transform.ToXML(_dtlLst).InnerXml;
                                        pXML = XElement.Parse(_pXMLStr);
                                        _rtnDtlLst = _dc.SetStockAdjustmentDtl(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();


                                        // If detail is deleted, items also be deleted
                                        List<GetStockAdjustmentItemResult> _itemLst = new List<GetStockAdjustmentItemResult>();
                                        if (_dtl.RecordState == "D") {
                                            List<GetStockAdjustmentItemLstResult> _delLst = new List<GetStockAdjustmentItemLstResult>();
                                            List<GetStockAdjustmentItemResult> _deleteLst = new List<GetStockAdjustmentItemResult>();
                                            _delLst = _dc.GetStockAdjustmentItemLst(_rtnDtlLst.FirstOrDefault().RowID, "zh-TW", 'A', 1, int.MaxValue).ToList();

                                            foreach (GetStockAdjustmentItemLstResult _result in _delLst) {
                                                _deleteLst.Add(new GetStockAdjustmentItemResult() {
                                                    RowID = _result.RowID,
                                                    wStockAdjustmentDtlRid = _result.wStockAdjustmentDtlRid,
                                                    wPurchaseRid = _result.wPurchaseRid,
                                                    wQty = _result.wQty,
                                                    wUnitCostHKD = _result.wUnitCostHKD ?? 0,
                                                    wStatus = _result.wStatus,
                                                    wCrtDt = _result.wCrtDt,
                                                    wCrtBy = _result.wCrtBy,
                                                    wUpdBy = _updBy,
                                                    wUpdDt = pRt.pDtlLst.FirstOrDefault().wUpdDt,
                                                    RecordState = "D"
                                                });
                                            }
                                            _pXMLStr = Transform.ToXML(_deleteLst).InnerXml;
                                            pXML = XElement.Parse(_pXMLStr);
                                            _rtnItemLst = _dc.SetStockAdjustmentItem(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();

                                        } else if (_dtl.RecordState == "U") {
                                            _dtlRid = _rtnDtlLst.FirstOrDefault().RowID;

                                            // Remove the Old records first
                                            List<GetStockAdjustmentItemLstResult> _delLst = new List<GetStockAdjustmentItemLstResult>();
                                            List<GetStockAdjustmentItemResult> _deleteLst = new List<GetStockAdjustmentItemResult>();
                                            _delLst = _dc.GetStockAdjustmentItemLst(_dtlRid, "zh-TW", 'A', 1, int.MaxValue).ToList();

                                            foreach (GetStockAdjustmentItemLstResult _result in _delLst) {
                                                _deleteLst.Add(new GetStockAdjustmentItemResult() {
                                                    RowID = _result.RowID,
                                                    wStockAdjustmentDtlRid = _result.wStockAdjustmentDtlRid,
                                                    wPurchaseRid = _result.wPurchaseRid,
                                                    wQty = _result.wQty,
                                                    wUnitCostHKD = _result.wUnitCostHKD ?? 0,
                                                    wStatus = _result.wStatus,
                                                    wCrtDt = _result.wCrtDt,
                                                    wCrtBy = _result.wCrtBy,
                                                    wUpdBy = _updBy,
                                                    wUpdDt = pRt.pDtlLst.FirstOrDefault().wUpdDt,
                                                    RecordState = "D"
                                                });
                                            }
                                            _pXMLStr = Transform.ToXML(_deleteLst).InnerXml;
                                            pXML = XElement.Parse(_pXMLStr);
                                            _rtnItemLst = _dc.SetStockAdjustmentItem(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();

                                            // Insert New Items List (I or U Action)
                                            if (pRt.pItemLst != null && pRt.pItemLst.Where(x => x.wStockAdjustmentDtlRid == _dtlRid && x.RecordState != "D").Count() > 0) {
                                                foreach (GetStockAdjustmentItemLstResult _item in pRt.pItemLst.Where(x => x.wStockAdjustmentDtlRid == _dtlRid && x.RecordState != "D").ToList()) {
                                                    GetStockAdjustmentItemResult _itemRec = new GetStockAdjustmentItemResult() {
                                                        RecordState = "I",
                                                        RowID = 0,
                                                        wStockAdjustmentDtlRid = _dtlRid,
                                                        wPurchaseRid = _item.wPurchaseRid,
                                                        wUnitCostHKD = _item.wUnitCostHKD ?? 0,
                                                        wQty = _item.wQty,
                                                        wCrtBy = _item.wCrtBy,
                                                        wCrtDt = _item.wCrtDt,
                                                        wUpdBy = _updBy,
                                                        wUpdDt = _item.wUpdDt,
                                                        wStatus = _item.wStatus
                                                    };
                                                    _itemLst = new List<GetStockAdjustmentItemResult>();
                                                    _itemLst.Add(_itemRec);
                                                    _pXMLStr = Transform.ToXML(_itemLst).InnerXml;
                                                    pXML = XElement.Parse(_pXMLStr);
                                                    _rtnItemLst = _dc.SetStockAdjustmentItem(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                                                }
                                            }

                                            // New Items
                                        } else if (_dtl.RecordState == "I") {
                                            if (pRt.pItemLst != null && _rtnDtlLst != null && _rtnDtlLst.Count() > 0) {
                                                _dtlRid = _rtnDtlLst.FirstOrDefault().RowID;
                                                if (pRt.pItemLst.Where(x => x.wStockAdjustmentDtlRid == _tempRid && x.RecordState != "D").Count() > 0) {
                                                    foreach (GetStockAdjustmentItemLstResult _item in pRt.pItemLst.Where(x => x.wStockAdjustmentDtlRid == _tempRid && x.RecordState != "D").ToList()) {
                                                        GetStockAdjustmentItemResult _itemRec = new GetStockAdjustmentItemResult() {
                                                            RecordState = _item.RecordState,
                                                            RowID = _item.RecordState == "I" ? 0 : _item.RowID,
                                                            wStockAdjustmentDtlRid = _dtlRid,
                                                            wPurchaseRid = _item.wPurchaseRid,
                                                            wUnitCostHKD = _item.wUnitCostHKD ?? 0,
                                                            wQty = _item.wQty,
                                                            wCrtBy = _item.wCrtBy,
                                                            wCrtDt = _item.wCrtDt,
                                                            wUpdBy = _updBy,
                                                            wUpdDt = _item.wUpdDt,
                                                            wStatus = _item.wStatus
                                                        };
                                                        _itemLst = new List<GetStockAdjustmentItemResult>();
                                                        _itemLst.Add(_itemRec);
                                                        _pXMLStr = Transform.ToXML(_itemLst).InnerXml;
                                                        pXML = XElement.Parse(_pXMLStr);
                                                        _rtnItemLst = _dc.SetStockAdjustmentItem(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }

                                // Recal Stock Invenotry
                                List<GetStockAdjustmentResult> _hdr = _dc.GetStockAdjustment(_hdrRid).ToList();
                                if (_hdr != null && _hdr.Count() > 0) {
                                    _hdr.ForEach(fe => fe.wUpdDt = DateTime.Now);
                                    _hdr.ForEach(fe => fe.RecordState = "U");
                                    _pXMLStr = Transform.ToXML(_hdr).InnerXml;
                                    pXML = XElement.Parse(_pXMLStr);

                                    var _hdrRtn = _dc.SetStockAdjustment(pXML, pRt.bMainCompNo, 0, "", ref pErrCode, ref pMsg).ToList();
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

        public List<GetStockMovementResult> GetStockMovement(GetStockMovementRt pRt, ref string pMsg) {
            List<GetStockMovementResult> _rtnList = new List<GetStockMovementResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetStockMovement(pRt.pRowID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetStockMovement", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetStockMovementDtlResult> GetStockMovementDtl(GetStockMovementDtlRt pRt, ref string pMsg) {
            List<GetStockMovementDtlResult> _rtnList = new List<GetStockMovementDtlResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetStockMovementDtl(pRt.pRowId).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetStockMovementDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetStockMovementDtlLstResult> GetStockMovementDtlLst(GetStockMovementDtlLstRt pRt, ref string pMsg) {
            List<GetStockMovementDtlLstResult> _rtnList = new List<GetStockMovementDtlLstResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetStockMovementDtlLst(pRt.pStockMovementRid, pRt.pLang, pRt.pStatus, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetStockMovementDtlLst", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetStockMovementItemResult> GetStockMovementItem(GetStockMovementItemRt pRt, ref string pMsg) {
            List<GetStockMovementItemResult> _rtnList = new List<GetStockMovementItemResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetStockMovementItem(pRt.pRowId).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetStockMovementItem", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetStockMovementItemLstResult> GetStockMovementItemLst(GetStockMovementItemLstRt pRt, ref string pMsg) {
            List<GetStockMovementItemLstResult> _rtnList = new List<GetStockMovementItemLstResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetStockMovementItemLst(pRt.pStockMovementDtlRid, pRt.pLang, pRt.pStatus, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetStockMovementItemLst", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetStockMovementLstResult> GetStockMovementLst(GetStockMovementLstRt pRt, ref string pMsg) {
            List<GetStockMovementLstResult> _rtnList = new List<GetStockMovementLstResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    string _pXMLStr;
                    XElement _outWarehouseRidXML = null;
                    XElement _inWarehouseRidXML = null;
                    if (pRt.pOutWarehouseRidXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pOutWarehouseRidXML).InnerXml;
                        _outWarehouseRidXML = XElement.Parse(_pXMLStr);
                    }

                    if (pRt.pInWarehouseRidXML != null) {
                        _pXMLStr = Transform.ToXML(pRt.pInWarehouseRidXML).InnerXml;
                        _inWarehouseRidXML = XElement.Parse(_pXMLStr);
                    }

                    _rtnList = _dc.GetStockMovementLst(pRt.pWarehouseInRid, pRt.pWarehouseOutRid, pRt.pOutFromDt, pRt.pOutToDt, pRt.pInFromDt, pRt.pInToDt,
                                                       pRt.pMovementStatus, pRt.pAgentCodeIn, pRt.pOutDepartmentCode, _outWarehouseRidXML, pRt.pInDepartmentCode, _inWarehouseRidXML, pRt.pLang, pRt.pStatus, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetStockMovementLst", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<SetStockMovementResult> SetStockMovement(SetStockMovementRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetStockMovementResult> _rtnLst = new List<SetStockMovementResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetStockMovement(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<SetStockMovementDtlResult> SetStockMovementDtl(SetStockMovementDtlRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetStockMovementDtlResult> _rtnLst = new List<SetStockMovementDtlResult>();
            try {
                var option = new TransactionOptions {
                    IsolationLevel = IsolationLevel.ReadCommitted,
                    Timeout = TimeSpan.FromSeconds(_TransactionScopeTimeOut)
                };
                using (var _ts = new TransactionScope(TransactionScopeOption.Required, option)) {
                    try {
                        using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                            XElement pXML = null;
                            string _pXMLStr = Transform.ToXML(pRt.pLst).InnerXml;
                            pXML = XElement.Parse(_pXMLStr);
                            _rtnLst = _dc.SetStockMovementDtl(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();

                            // Get and Update Top Level
                            if (_rtnLst != null && _rtnLst.Count() > 0) {
                                List<GetStockMovementResult> _topLvlList = _dc.GetStockMovement(pRt.pLst.FirstOrDefault().wStockMovementRid).ToList();
                                if (_topLvlList != null && _topLvlList.Count() > 0) {
                                    GetStockMovementResult _topLvlRec = _topLvlList.FirstOrDefault();
                                    _topLvlRec.wUpdDt = (DateTime)DateTime.Now;
                                    _topLvlRec.RecordState = "U";
                                    List<GetStockMovementResult> _changeTopLst = new List<GetStockMovementResult>();
                                    _changeTopLst.Add(_topLvlRec);
                                    _pXMLStr = Transform.ToXML(_changeTopLst).InnerXml;
                                    pXML = XElement.Parse(_pXMLStr);
                                    List<SetStockMovementResult> _rtnChangeTopLst = _dc.SetStockMovement(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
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
        public List<SetStockMovementItemResult> SetStockMovementItem(SetStockMovementItemRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetStockMovementItemResult> _rtnLst = new List<SetStockMovementItemResult>();

            try {
                var option = new TransactionOptions {
                    IsolationLevel = IsolationLevel.ReadCommitted,
                    Timeout = TimeSpan.FromSeconds(_TransactionScopeTimeOut)
                };

                using (var _ts = new TransactionScope(TransactionScopeOption.Required, option)) {
                    try {
                        using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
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

        public List<GetStockInventoryLstResult> GetStockInventoryLst(GetStockInventoryLstRt pRt, ref string pMsg) {
            List<GetStockInventoryLstResult> _rtnList = new List<GetStockInventoryLstResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetStockInventoryLst(pRt.pWarehouseRid, pRt.pItemRid, pRt.pCategoryRid, pRt.pAgentCodeIn, pRt.pLang, pRt.pStatus, pRt.pLotNo, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetStockInventoryLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetStockInventorySummaryLstResult> GetStockInventorySummaryLst(GetStockInventorySummaryLstRt pRt, ref string pMsg) {
            List<GetStockInventorySummaryLstResult> _rtnList = new List<GetStockInventorySummaryLstResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetStockInventorySummaryLst(pRt.pWarehouseRid, pRt.pItemRid, pRt.pCategoryRid, pRt.pAgentCodeIn, pRt.pLang, pRt.pStatus, pRt.pLotNo, pRt.pHadStockGoods, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetStockInventorySummaryLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetStockInventoryTotalLstResult> GetStockInventoryTotalLst(GetStockInventoryTotalLstRt pRt, ref string pMsg) {
            List<GetStockInventoryTotalLstResult> _rtnList = new List<GetStockInventoryTotalLstResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetStockInventoryTotalLst(pRt.pWarehouseRid, pRt.pItemRid, pRt.pCategoryRid, pRt.pAgentCodeIn, pRt.pLang, pRt.pStatus, pRt.pLotNo, pRt.pHadStockGoods, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetStockInventoryTotalLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetPurchaseDtlLstByItemResult> GetPurchaseDtlLstByItem(GetPurchaseDtlLstByItemRt pRt, ref string pMsg) {
            List<GetPurchaseDtlLstByItemResult> _rtnList = new List<GetPurchaseDtlLstByItemResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetPurchaseDtlLstByItem(pRt.pWarehouseRid, pRt.pPurchaseRid, pRt.pItemRid, pRt.pLang, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetPurchaseDtlLstByItem", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetStockAdjustmentDtlLstByItemResult> GetStockAdjustmentDtlLstByItem(GetStockAdjustmentDtlLstByItemRt pRt, ref string pMsg) {
            List<GetStockAdjustmentDtlLstByItemResult> _rtnList = new List<GetStockAdjustmentDtlLstByItemResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetStockAdjustmentDtlLstByItem(pRt.pWarehouseRid, pRt.pPurchaseRid, pRt.pItemRid, pRt.pLang, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetStockAdjustmentDtlLstByItem", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetStockMovementDtlLstByItemResult> GetStockMovementDtlLstByItem(GetStockMovementDtlLstByItemRt pRt, ref string pMsg) {
            List<GetStockMovementDtlLstByItemResult> _rtnList = new List<GetStockMovementDtlLstByItemResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetStockMovementDtlLstByItem(pRt.pWarehouseRid, pRt.pItemRid, pRt.pLang, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetStockMovementDtlLstByItem", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetStockSalesDtlLstByItemResult> GetStockSalesDtlLstByItem(GetStockSalesDtlLstByItemRt pRt, ref string pMsg) {
            List<GetStockSalesDtlLstByItemResult> _rtnList = new List<GetStockSalesDtlLstByItemResult>();
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetStockSalesDtlLstByItem(pRt.pWarehouseRid, pRt.pItemRid, pRt.pLang, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetStockSalesDtlLstByItem", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void CheckIsStockEnough(long pRowID, string pType, ref bool? pResult) {
            try {
                using (InventoryDataContext _dc = new InventoryDataContext(_CRMconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _dc.CheckIsStockEnough(pRowID, pType, ref pResult);
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("CheckIsStockEnough", _ex);
                throw new Exception(_ex.Message);
            }
        }

    }
}
