using Newtonsoft.Json;
using RollsMary.Share;
using RollsMary.Share.Models;
using RollsMary.WebAPI.SUN.DataContext.SUN_SUNERPDataContext;
using RollsMary.WebAPI.SUN.Models.RequestModels.V2;
using RollsMary.WebAPI.SUN.Models.ResponseModels.V2;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Info {
    public class DataAccessObject {
        public string __cs = ConfigurationManager.ConnectionStrings["SUNERPConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["SUNERPConnectionString"].ConnectionString;
        public string __csMary = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;

        #region "18.1"
        /// <summary>
        /// 18.1 Get Agent  Chip Tran 存款結賒
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentChipTranListRp GetAgentChipTranList(GetAgentChipTranListRt pRt) {
            GetAgentChipTranListRp _rp = new GetAgentChipTranListRp();
            _rp.code = "0";
            if (string.IsNullOrEmpty(pRt.LvlAgentCodeIn)) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            } else {

                try {
                    using (SUN_SUNERPDataContext _dc = new SUN_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 30;
                        List<SUN_GetAgentChipTranListResult> _list = new List<SUN_GetAgentChipTranListResult>();
                        //基本設定
                        _list = _dc.SUN_GetAgentChipTranList(pRt.LvlAgentCodeIn).ToList();
                        if (_list.Any()) {
                            var _dataList = _list.Where(s => s.JsonType == "DATA").ToList();
                            _rp.Data = new List<GetAgentChipTranListDataModel>();
                            if (_dataList != null) {
                                foreach (var _agentItem in _dataList) {
                                    var _ChipCodeList = new List<ChipCodeListDataModel>();
                                    _list.Where(s => s.JsonType == "SUBLIST" && s.AgentCodeIn == _agentItem.AgentCodeIn).ToList().ForEach(s =>
                                            _ChipCodeList.Add(new ChipCodeListDataModel() {
                                                ChipCode = s.CurrCode,
                                                Amount = s.Amount ?? 0
                                            }));
                                    _rp.Data.Add(new GetAgentChipTranListDataModel() {
                                        AgentCName = _agentItem.AgentCName,
                                        AgentCodeIn = _agentItem.AgentCodeIn,
                                        AgentCode = _agentItem.AgentCode,
                                        TotalAmount = (_agentItem.Amount ?? 0),
                                        ChipCodeList = _ChipCodeList
                                    }
                                        );
                                }


                            }

                        }

                    }
                } catch (Exception _ex) {
                    _rp.code = "999";
                    _rp.msg = _ex.Message;
                }

            }

            return _rp;
        }

        /// <summary>
        /// 18.1.1 Get Agent Chip Tran Dtl 存款結賒Details
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentChipTranDtlRp GetAgentChipTranDtl(GetAgentProfileChipTranDtlRt pRt) {
            GetAgentChipTranDtlRp _rp = new GetAgentChipTranDtlRp();
            _rp.code = "0";
            if (string.IsNullOrEmpty(pRt.AgentCodeIn) || string.IsNullOrEmpty(pRt.ChipCode) || pRt.TotalAmount == 0) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    using (SUN_SUNERPDataContext _dc = new SUN_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        var _list = _dc.SUN_GetAgentChipTranDtl(pRt.AgentCodeIn, pRt.ChipCode).ToList();
                        _rp.Data = new List<GetAgentChipTranDtlDataModel>();
                        if (_list != null) {
                            _list.ForEach(s =>
                                _rp.Data.Add(new GetAgentChipTranDtlDataModel() {
                                    TranType = s.TranType,
                                    CurDateTime = s.CurDateTime,
                                    AgentCName = s.AgentCName,
                                    DepositorCName = s.CustCName,
                                    StoreType = s.StoreTypeCode,
                                    CashChip = s.CashChip,
                                    Balance = s.Balance ?? 0,
                                    CompCName = s.CompCName,
                                    UpdByCName = s.UpdByCName,
                                    Remark = s.Remark
                                }));
                        }


                    }

                } catch (Exception _ex) {
                    _rp.code = "999";
                    _rp.msg = _ex.Message;
                }

            }
            return _rp;
        }

        #endregion "end 18.1"

        #region   "18.2"
        /// <summary>
        /// 18.2.1 Get Agent Profile OverdueMarkerSet 下線過期出碼通知
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentProfileOverdueMarkerSetRp GetAgentProfileOverdueMarkerSet(GetAgentProfileOverdueMarkerSetRt pRt) {
            GetAgentProfileOverdueMarkerSetRp _rp = new GetAgentProfileOverdueMarkerSetRp();
            _rp.code = "0";
            if (string.IsNullOrEmpty(pRt.AgentCodeIn)) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    using (SUN_SUNERPDataContext _dc = new SUN_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        List<SUN_GetAgentProfileOverdueMarkerSetResult> _lst = new List<SUN_GetAgentProfileOverdueMarkerSetResult>();
                        _lst = _dc.SUN_GetAgentProfileOverdueMarkerSet(pRt.AgentCodeIn).ToList();
                        if (_lst.Any()) {
                            _rp.Data = _lst.FirstOrDefault().CastWithPropertyNames<GetAgentProfileOverdueMarkerSetDataModel>();
                        }
                    }

                } catch (Exception _ex) {
                    _rp.code = "999";
                    _rp.msg = _ex.Message;
                }

            }

            return _rp;
        }

        #endregion "end 18.2"

        #region   "18.3"
        /// <summary>
        ///18.3.1 Get Agent Profile Condition Set  下線戶口條件設定
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentProfileConditionSetRp GetAgentProfileConditionSet(GetAgentProfileConditionSetRt pRt) {
            GetAgentProfileConditionSetRp _rp = new GetAgentProfileConditionSetRp();
            _rp.code = "0";
            if (string.IsNullOrEmpty(pRt.AgentCodeIn)) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    using (SUN_SUNERPDataContext _dc = new SUN_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        List<SUN_GetAgentProfileConditionSetResult> _lst = new List<SUN_GetAgentProfileConditionSetResult>();
                        _lst = _dc.SUN_GetAgentProfileConditionSet(pRt.AgentCodeIn).ToList();
                        if (_lst.Any()) {
                            _rp.Data = _lst.FirstOrDefault().CastWithPropertyNames<GetAgentProfileConditionSetDataModel>();
                        }
                    }

                } catch (Exception _ex) {
                    _rp.code = "999";
                    _rp.msg = _ex.Message;
                }


            }
            return _rp;
        }
        #endregion "end 18.3"

        #region   "18.4"
        /// <summary>
        /// 18.4.1 Get Agent Profile CommSet List   佣金設定
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentProfileCommSetListRp GetAgentProfileCommSetList(GetAgentProfileCommSetListRt pRt) {
            GetAgentProfileCommSetListRp _rp = new GetAgentProfileCommSetListRp();
            _rp.code = "0";
            if (string.IsNullOrEmpty(pRt.AgentCodeIn)) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            } else {

                try {
                    using (SUN_SUNERPDataContext _dc = new SUN_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 30;
                        List<SUN_GetAgentProfileCommSetListResult> _list = new List<SUN_GetAgentProfileCommSetListResult>();
                        //基本設定
                        _list = _dc.SUN_GetAgentProfileCommSetList(pRt.AgentCodeIn, pRt.ProfileTranType).ToList();
                        if (_list.Any()) {
                            SUN_GetAgentProfileCommSetListResult _agentCommSet = _list.Where(s => s.JsonType == "AGENT").FirstOrDefault();
                            if (_agentCommSet == null) {
                                _rp.code = "1000";
                                _rp.msg = "ERR_RECORD_NOT_EXIST";
                            } else {
                                var _commList = new List<GetAgentProfileCommSetCommListModel>();
                                _list.Where(s => s.JsonType == "COMMLIST").ToList().ForEach(s =>
                                    _commList.Add(new GetAgentProfileCommSetCommListModel() {
                                        RollTypeGroup = s.RollTypeGroup,
                                        UseAdvanced = s.UseAdvanced,
                                        CommRateCurrMonth = s.CommRateCurrMonth ?? 0,
                                        CommRateNextMonth = s.CommRateNextMonth,
                                        DefaultCommRate = s.DefaultCommRate
                                    }));
                                _rp.Data = new GetAgentProfileCommSetDataModel() {
                                    AgentCodeIn = _agentCommSet.AgentCodeIn,
                                    ProfileTranType = _agentCommSet.ProfileTranType,
                                    CommList = _commList

                                };
                            }

                        }

                    }
                } catch (Exception _ex) {
                    _rp.code = "999";
                    _rp.msg = _ex.Message;
                }
            }
            return _rp;
        }


        /// <summary>
        /// 18.4.2 Get Agent Profile CommSet Location List    佣金設定-地区
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentProfileCommSetLocationListRp GetAgentProfileCommSetLocationList(GetAgentProfileCommSetLocationListRt pRt) {
            GetAgentProfileCommSetLocationListRp _rp = new GetAgentProfileCommSetLocationListRp();
            _rp.code = "0";
            if (string.IsNullOrEmpty(pRt.AgentCodeIn)) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    using (SUN_SUNERPDataContext _dc = new SUN_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 30;
                        List<SUN_GetAgentProfileCommSetLocationListResult> _list = new List<SUN_GetAgentProfileCommSetLocationListResult>();
                        //地區
                        int _baseLevel = 2;
                        _list = _dc.SUN_GetAgentProfileCommSetLocationList(pRt.AgentCodeIn, pRt.ProfileTranType, pRt.RollTypeGroup).ToList();
                        if (_list.Any()) {
                            SUN_GetAgentProfileCommSetLocationListResult _agentCommSet = _list.Where(s => s.JsonType == "AGENT").FirstOrDefault();
                            if (_agentCommSet == null) {
                                _rp.code = "1000";
                                _rp.msg = "ERR_RECORD_NOT_EXIST";
                            } else {
                                var _commList = new List<GetAgentProfileCommSetLocationCommListModel>();
                                _list.Where(s => s.JsonType == "COMMLIST").ToList().ForEach(s =>
                                    _commList.Add(new GetAgentProfileCommSetLocationCommListModel() {
                                        LocationGrp = s.LocationGrp,
                                        LocationGrpName = s.LocationGrpName,
                                        UseAdvancedLoc = s.UseAdvanced,
                                        CommRateCurrMonth = s.CommRateCurrMonth ?? 0,
                                        CommRateNextMonth = s.CommRateNextMonth,
                                        HavePoint = s.HavePoint,
                                        DefaultCommRate = s.DefaultCommRate
                                    }));
                                _rp.Data = new GetAgentProfileCommSetLocationDataModel() {
                                    AgentCodeIn = _agentCommSet.AgentCodeIn,
                                    ProfileTranType = _agentCommSet.ProfileTranType,
                                    RollTypeGroup = _agentCommSet.RollTypeGroup,
                                    UseAdvanced = _agentCommSet.UseAdvanced,
                                    CommList = _commList

                                };
                            }

                        }

                    }
                } catch (Exception _ex) {
                    _rp.code = "999";
                    _rp.msg = _ex.Message;
                }
            }
            return _rp;
        }


        /// <summary>
        /// 18.4.3 Get Agent Profile CommSet Comp List   佣金設定-公司(按地區列表該地區所有公司)
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentProfileCommSetCompListRp GetAgentProfileCommSetCompList(GetAgentProfileCommSetCompListRt pRt) {
            GetAgentProfileCommSetCompListRp _rp = new GetAgentProfileCommSetCompListRp();
            _rp.code = "0";
            if (string.IsNullOrEmpty(pRt.AgentCodeIn)) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    using (SUN_SUNERPDataContext _dc = new SUN_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 30;
                        List<SUN_GetAgentProfileCommSetCompListResult> _list = new List<SUN_GetAgentProfileCommSetCompListResult>();
                        //公司(按地區列表該地區所有公司)
                        int _baseLevel = 3;
                        _list = _dc.SUN_GetAgentProfileCommSetCompList(pRt.AgentCodeIn, pRt.ProfileTranType, pRt.RollTypeGroup, pRt.LocationGrp).ToList();
                        if (_list.Any()) {
                            SUN_GetAgentProfileCommSetCompListResult _agentCommSet = _list.Where(s => s.JsonType == "AGENT").FirstOrDefault();
                            if (_agentCommSet == null) {
                                _rp.code = "1000";
                                _rp.msg = "ERR_RECORD_NOT_EXIST";
                            } else {
                                var _commList = new List<GetAgentProfileCommSetCompCommListModel>();
                                _list.Where(s => s.JsonType == "COMMLIST").ToList().ForEach(s =>
                                    _commList.Add(new GetAgentProfileCommSetCompCommListModel() {
                                        CompNo = s.CompNo ?? 10,
                                        CageCodeIn = s.CageCodeIn,
                                        CageCName = s.CageCName,
                                        UseAdvancedComp = s.UseAdvanced,
                                        CommRateCurrMonth = s.CommRateCurrMonth ?? 0,
                                        CommRateNextMonth = s.CommRateNextMonth,
                                        HavePoint = s.HavePoint,
                                        DefaultCommRate = s.DefaultCommRate
                                    }));
                                _rp.Data = new GetAgentProfileCommSetCompDataModel() {
                                    AgentCodeIn = _agentCommSet.AgentCodeIn,
                                    ProfileTranType = _agentCommSet.ProfileTranType,
                                    RollTypeGroup = _agentCommSet.RollTypeGroup,
                                    UseAdvanced = _agentCommSet.UseAdvanced,
                                    LocationGrp = _agentCommSet.LocationGrp,
                                    CommList = _commList

                                };
                            }

                        }

                    }
                } catch (Exception _ex) {
                    _rp.code = "999";
                    _rp.msg = _ex.Message;
                }

            }

            return _rp;
        }


        /// <summary>
        /// 18.4.4  Get Agent Profile CommSet CurrCode List   佣金設定-按貨幣
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentProfileCommSetCurrCodeListRp GetAgentProfileCommSetCurrCodeList(GetAgentProfileCommSetCurrCodeListRt pRt) {
            GetAgentProfileCommSetCurrCodeListRp _rp = new GetAgentProfileCommSetCurrCodeListRp();
            _rp.code = "0";
            if (string.IsNullOrEmpty(pRt.AgentCodeIn)) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    using (SUN_SUNERPDataContext _dc = new SUN_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 30;
                        List<SUN_GetAgentProfileCommSetCurrCodeListResult> _list = new List<SUN_GetAgentProfileCommSetCurrCodeListResult>();
                        //公司(按地區列表該地區所有公司)
                        int _baseLevel = 4;
                        _list = _dc.SUN_GetAgentProfileCommSetCurrCodeList(pRt.AgentCodeIn, pRt.ProfileTranType, pRt.RollTypeGroup, pRt.CompNo, pRt.CageCodeIn).ToList();
                        if (_list.Any()) {
                            SUN_GetAgentProfileCommSetCurrCodeListResult _agentCommSet = _list.Where(s => s.JsonType == "AGENT").FirstOrDefault();
                            if (_agentCommSet == null) {
                                _rp.code = "1000";
                                _rp.msg = "ERR_RECORD_NOT_EXIST";
                            } else {
                                var _commList = new List<GetAgentProfileCommSetCurrCodeCommListModel>();
                                _list.Where(s => s.JsonType == "COMMLIST").ToList().ForEach(s =>
                                    _commList.Add(new GetAgentProfileCommSetCurrCodeCommListModel() {
                                        CurrCode = s.CurrCode,
                                        UseAdvancedCurrCode = s.UseAdvanced,
                                        CommRateCurrMonth = s.CommRateCurrMonth ?? 0,
                                        CommRateNextMonth = s.CommRateNextMonth,
                                        HavePoint = s.HavePoint,
                                        DefaultCommRate = s.DefaultCommRate
                                    }));
                                _rp.Data = new GetAgentProfileCommSetCurrCodeDataModel() {
                                    AgentCodeIn = _agentCommSet.AgentCodeIn,
                                    ProfileTranType = _agentCommSet.ProfileTranType,
                                    RollTypeGroup = _agentCommSet.RollTypeGroup,
                                    UseAdvanced = _agentCommSet.UseAdvanced,
                                    CompNo = _agentCommSet.CompNo ?? 0,
                                    CageCodeIn = _agentCommSet.CageCodeIn,
                                    CommList = _commList

                                };
                            }

                        }

                    }
                } catch (Exception _ex) {
                    _rp.code = "999";
                    _rp.msg = _ex.Message;
                }

            }

            return _rp;
        }

        #endregion "18.4"

        #region  "18.5"

        /// <summary>
        /// 18.5.1 Get Agent Profile BPlayRatio List  B仔佔成
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentProfileBPlayRatioListRp GetAgentProfileBPlayRatioList(GetAgentProfileBPlayRatioListRt pRt) {
            GetAgentProfileBPlayRatioListRp _rp = new GetAgentProfileBPlayRatioListRp();
            _rp.code = "0";
            if (string.IsNullOrEmpty(pRt.AgentCodeIn)) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    using (SUN_SUNERPDataContext _dc = new SUN_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 30;
                        List<SUN_GetAgentProfileBPlayRatioListResult> _list = new List<SUN_GetAgentProfileBPlayRatioListResult>();
                        //基本設定
                        _list = _dc.SUN_GetAgentProfileBPlayRatioList(pRt.AgentCodeIn, pRt.ProfileTranType).ToList();
                        if (_list.Any()) {
                            SUN_GetAgentProfileBPlayRatioListResult _data = _list.Where(s => s.JsonType == "DATA").FirstOrDefault();
                            if (_data == null) {
                                _rp.code = "1000";
                                _rp.msg = "ERR_RECORD_NOT_EXIST";
                            } else {
                                var _subList = new List<GetAgentProfileBPlayRatioCommListModel>();
                                _list.Where(s => s.JsonType == "SUBLIST").ToList().ForEach(s =>
                                    _subList.Add(new GetAgentProfileBPlayRatioCommListModel() {
                                        LocationGrp = s.LocationGrp,
                                        LocationGrpName = s.LocationGrpName,
                                        UseAdvancedLoc = s.UseAdvanced,
                                        CanBPlayMaxRatio = s.CanBPlayMaxRatio
                                    }));
                                _rp.Data = new GetAgentProfileBPlayRatioDataModel() {
                                    AgentCodeIn = _data.AgentCodeIn,
                                    ProfileTranType = _data.ProfileTranType,
                                    UseAdvanced = _data.UseAdvanced,
                                    CommList = _subList

                                };
                            }

                        }

                    }
                } catch (Exception _ex) {
                    _rp.code = "999";
                    _rp.msg = _ex.Message;
                }

            }
            return _rp;
        }




        /// <summary>
        /// 18.5.2 Get Agent Profile BPlayRatio  Comp List  B仔佔成-地區（澳門） 
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentProfileBPlayRatioCompListRp GetAgentProfileBPlayRatioCompList(GetAgentProfileBPlayRatioCompListRt pRt) {
            GetAgentProfileBPlayRatioCompListRp _rp = new GetAgentProfileBPlayRatioCompListRp();
            _rp.code = "0";
            if (string.IsNullOrEmpty(pRt.AgentCodeIn)) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    using (SUN_SUNERPDataContext _dc = new SUN_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 30;
                        List<SUN_GetAgentProfileBPlayRatioCompListResult> _list = new List<SUN_GetAgentProfileBPlayRatioCompListResult>();
                        //基本設定
                        _list = _dc.SUN_GetAgentProfileBPlayRatioCompList(pRt.AgentCodeIn, pRt.LocationGrp, pRt.ProfileTranType).ToList();
                        if (_list.Any()) {
                            SUN_GetAgentProfileBPlayRatioCompListResult _data = _list.Where(s => s.JsonType == "DATA").FirstOrDefault();
                            if (_data == null) {
                                _rp.code = "1000";
                                _rp.msg = "ERR_RECORD_NOT_EXIST";
                            } else {
                                var _subList = new List<GetAgentProfileBPlayRatioCompCommListModel>();
                                _list.Where(s => s.JsonType == "SUBLIST").ToList().ForEach(s =>
                                    _subList.Add(new GetAgentProfileBPlayRatioCompCommListModel() {
                                        CompNo = s.CompNo,
                                        CageCodeIn = s.CageCodeIn,
                                        CageCName = s.CageCName,
                                        UseAdvancedComp = s.UseAdvanced,
                                        CanBPlayMaxRatio = s.CanBPlayMaxRatio
                                    }));
                                _rp.Data = new GetAgentProfileBPlayRatioCompDataModel() {
                                    AgentCodeIn = _data.AgentCodeIn,
                                    ProfileTranType = _data.ProfileTranType,
                                    LocationGrp = _data.LocationGrp,
                                    UseAdvanced = _data.UseAdvanced,
                                    CommList = _subList

                                };
                            }

                        }

                    }
                } catch (Exception _ex) {
                    _rp.code = "999";
                    _rp.msg = _ex.Message;
                }

            }

            return _rp;
        }

        #endregion "18.5"

        #region  "18.6"
        /// <summary>
        /// 18.6.1 Get Agent Profile IndeAgentSet List  下線獨立戶口設置 
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentProfileConditionSetListRp GetAgentProfileConditionSetList(GetAgentProfileConditionSetListRt pRt) {
            GetAgentProfileConditionSetListRp _rp = new GetAgentProfileConditionSetListRp();
            _rp.code = "0";
            if (string.IsNullOrEmpty(pRt.AgentCodeIn)) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            } else {

                try {
                    using (SUN_SUNERPDataContext _dc = new SUN_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        List<SUN_GetAgentProfileConditionSetListResult> _lst = new List<SUN_GetAgentProfileConditionSetListResult>();
                        _lst = _dc.SUN_GetAgentProfileConditionSetList(pRt.AgentCodeIn).ToList();
                        if (_lst.Any()) {
                            _rp.Data = _lst.Select(s => s.CastWithPropertyNames<GetAgentProfileConditionSetListDataModel>()).ToList();
                        }


                    }

                } catch (Exception _ex) {
                    _rp.code = "999";
                    _rp.msg = _ex.Message;
                }
            }


            return _rp;
        }

        /// <summary>
        /// 18.6.2 Get Agent Profile SelfConditionSet    下線獨立戶口設置 （本戶口設定）
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentProfileSelfConditionSetRp GetAgentProfileSelfConditionSet(GetAgentProfileSelfConditionSetRt pRt) {
            GetAgentProfileSelfConditionSetRp _rp = new GetAgentProfileSelfConditionSetRp();
            _rp.code = "0";
            if (string.IsNullOrEmpty(pRt.AgentCodeIn)) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    using (SUN_SUNERPDataContext _dc = new SUN_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        List<SUN_GetAgentProfileSelfConditionSetResult> _lst = new List<SUN_GetAgentProfileSelfConditionSetResult>();
                        _lst = _dc.SUN_GetAgentProfileSelfConditionSet(pRt.AgentCodeIn).ToList();
                        if (_lst.Any()) {
                            _rp.Data = _lst.FirstOrDefault().CastWithPropertyNames<GetAgentProfileSelfConditionSetDataModel>();
                        }


                    }

                } catch (Exception _ex) {
                    _rp.code = "999";
                    _rp.msg = _ex.Message;
                }
            }

            return _rp;
        }

        /// <summary>
        /// 18.6.3 Get Agent Profile IndeAgentDownSet    下線獨立戶口設置 （下線戶口設定）
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentProfileDownConditionSetRp GetAgentProfileDownConditionSet(GetAgentProfileDownConditionSetRt pRt) {
            GetAgentProfileDownConditionSetRp _rp = new GetAgentProfileDownConditionSetRp();
            _rp.code = "0";
            if (string.IsNullOrEmpty(pRt.AgentCodeIn)) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    using (SUN_SUNERPDataContext _dc = new SUN_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        var _lst = _dc.SUN_GetAgentProfileDownConditionSet(pRt.AgentCodeIn).ToList();
                        if (_lst.Any()) {
                            _rp.Data = _lst.FirstOrDefault().CastWithPropertyNames<GetAgentProfileDownConditionSetDataModel>();
                        }
                    }

                } catch (Exception _ex) {
                    _rp.code = "999";
                    _rp.msg = _ex.Message;
                }

            }

            return _rp;
        }

        /// <summary>
        /// 18.6.4 Get Agent Profile CreditSet  List  下線獨立戶口設置 （批額設定）
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentProfileCreditSetListRp GetAgentProfileCreditSetList(GetAgentProfileCreditSetListRt pRt) {
            GetAgentProfileCreditSetListRp _rp = new GetAgentProfileCreditSetListRp();
            _rp.code = "0";
            if (string.IsNullOrEmpty(pRt.AgentCodeIn)) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                //demo data 
                try {
                    using (SUN_SUNERPDataContext _dc = new SUN_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 30;
                        List<SUN_GetAgentProfileCreditSetListResult> _list = new List<SUN_GetAgentProfileCreditSetListResult>();
                        _list = _dc.SUN_GetAgentProfileCreditSetList(pRt.AgentCodeIn).ToList();
                        if (_list.Any()) {
                            SUN_GetAgentProfileCreditSetListResult _agentCommSet = _list.Where(s => s.JsonType == "AGENT").FirstOrDefault();
                            if (_agentCommSet == null) {
                                _rp.code = "1000";
                                _rp.msg = "ERR_RECORD_NOT_EXIST";
                            } else {
                                var _commList = new List<GetAgentProfileCreditSetListModel>();
                                _list.Where(s => s.JsonType == "LIST").ToList().ForEach(s =>
                                    _commList.Add(new GetAgentProfileCreditSetListModel() {
                                        CurrCode = s.CurrCode,
                                        HighestCreditAmt = s.HighestCreditAmt,
                                        CreditAmtTemp = s.CreditAmtTemp,
                                        CreditStatus = s.CreditStatus
                                    }));
                                _rp.Data = new GetAgentProfileCreditSetDataModel() {
                                    AgentCodeIn = _agentCommSet.AgentCodeIn,
                                    List = _commList

                                };
                            }

                        }

                    }
                } catch (Exception _ex) {
                    _rp.code = "999";
                    _rp.msg = _ex.Message;
                }

            }

            return _rp;
        }

        /// <summary>
        /// 18.6.5 Check For SetAgentProfileCreditSet   (Check 批額設定）
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public CheckForSetAgentProfileCreditSetRp CheckForSetAgentProfileCreditSet(CheckForSetAgentProfileCreditSetRt pRt) {
            CheckForSetAgentProfileCreditSetRp _rp = new CheckForSetAgentProfileCreditSetRp();
            _rp.code = "0";
            //check param
            if (pRt.AgentProfileCreditSetData.Count == 0) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                BaseJsonModel _baseJsonModel = new BaseJsonModel() {
                    TestMode = "",
                    NonceToken = "",
                    LastUpdDT = ""
                };
                int? _errCode = 0;
                string _errMsg = "";

                try {
                    using (SUN_SUNERPDataContext _dc = new SUN_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        string _pBaseJson = string.Empty;
                        string _pJson = string.Empty;
                        _pBaseJson = JsonConvert.SerializeObject(_baseJsonModel);
                        _pJson = JsonConvert.SerializeObject(pRt.AgentProfileCreditSetData);
                        _dc.SUN_CheckForSetAgentProfileCreditSet(_pBaseJson, _pJson, 'N', ref _errCode, ref _errMsg);
                        if (_errCode != 0) {
                            _rp.code = Convert.ToString(_errCode);
                            _rp.msg = _errMsg;
                        } else {
                            _rp.msg = "OK";
                        }
                    }
                } catch (Exception _ex) {
                    _rp.code = "999";
                    _rp.msg = _ex.Message;
                }
            }
            return _rp;

        }

        #endregion "END 18.6"

        #region "18.7"
        /// <summary>
        ///18.7.1 Get Agent Profile Hold Chip Tran 凍結下線存款
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentProfileHoldChipTranListRp GetAgentProfileHoldChipTranList(GetAgentProfileHoldChipTranListRt pRt) {
            GetAgentProfileHoldChipTranListRp _rp = new GetAgentProfileHoldChipTranListRp();
            _rp.code = "0";
            if (string.IsNullOrEmpty(pRt.LvlAgentCodeIn)) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                using (SUN_SUNERPDataContext _dc = new SUN_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 45;
                    List<SUN_GetAgentProfileHoldChipTranListResult> _lst = new List<SUN_GetAgentProfileHoldChipTranListResult>();
                    _lst = _dc.SUN_GetAgentProfileHoldChipTranList(pRt.LvlAgentCodeIn).ToList();
                    if (_lst.Any()) {
                        // _rp.Data = _lst.Select(s => s.CastWithPropertyNames<GetAgentProfileHoldChipTranListDataModel>()).ToList();
                        var _dataList = new List<GetAgentProfileHoldChipTranListDataModel>();
                        _lst.ForEach(s =>
                            _dataList.Add(new GetAgentProfileHoldChipTranListDataModel() {
                                RowID = s.RowID,
                                AgentCodeIn = s.AgentCodeIn,
                                AgentCodeDisplay = s.AgentCodeDisplay,
                                RequestRefNo = s.RequestRefNo,
                                HoldType = s.HoldType,
                                ExpiryType = s.ExpiryType,
                                ExpiryDate = s.ExpiryDate,
                                CurrCode = s.CurrCode,
                                HoldChipAmt = s.HoldChipAmt,
                                ConfirmUserCName = s.ConfirmByCName,
                                ConfirmCompCName = s.ConfirmCompCName,
                                HoldStatus = s.HoldStatus,
                                CrtTimestamp = s.CrtTimestamp,
                                UpdDt = DateTime.UtcNow
                            }));
                        _rp.Data = _dataList;
                    }


                }

            }
            return _rp;
        }
        #endregion "18.7"

        #region "18.8"
        /// <summary>
        /// 18.8  取得APP Setting(股東是否可在APP進行修改)
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentProfileSettingRp GetAgentProfileSetting(GetAgentProfileSettingRt pRt) {
            GetAgentProfileSettingRp _rp = new GetAgentProfileSettingRp();
            _rp.code = "0";
            if (string.IsNullOrEmpty(pRt.AgentCodeIn)) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    using (SUN_SUNERPDataContext _dc = new SUN_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        var _data = _dc.SUN_GetAgentProfileSetting(pRt.AgentCodeIn).FirstOrDefault();
                        if (_data != null) {
                            _rp.Data = new GetAgentProfileSettingDataModel() {
                                AgentCodeIn = _data.AgentCodeIn,
                                EnableAppsSetting = _data.EnableAppsSetting,
                                IsShareHolder = _data.IsShareHolder
                            };
                        }


                    }

                } catch (Exception _ex) {
                    _rp.code = "999";
                    _rp.msg = _ex.Message;
                }
            }
            return _rp;
        }
        #endregion "18.8"

        #region "18.9"
        /// <summary>
        ///18.9 Get CurrList ByCompNo 取得地區公司
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetCurrListByCompNoRp GetCurrListByCompNo(GetCurrListByCompNoRt pRt) {
            GetCurrListByCompNoRp _rp = new GetCurrListByCompNoRp();
            _rp.code = "0";
            if (pRt.CompNo < 0) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    using (SUN_SUNERPDataContext _dc = new SUN_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        List<SUN_GetCurrListByCompNoResult> _lst = new List<SUN_GetCurrListByCompNoResult>();
                        _lst = _dc.SUN_GetCurrListByCompNo(pRt.CompNo).ToList();
                        if (_lst.Any()) {
                            _rp.Data = _lst.Select(s => s.CastWithPropertyNames<GetCurrListByCompNoDataModel>()).ToList();
                        }

                    }

                } catch (Exception _ex) {
                    _rp.code = "999";
                    _rp.msg = _ex.Message;
                }
            }
            return _rp;
        }
        #endregion "18.9"

        #region "18.10"
        /// <summary>
        ///18.10 Get  All CurrList  取得所有地區公司貨幣
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAllCurrListRp GetAllCurrList(GetAllCurrListRt pRt) {
            GetAllCurrListRp _rp = new GetAllCurrListRp();
            _rp.code = "0";

            //check param
            //不用傳Param

            try {
                using (SUN_SUNERPDataContext _dc = new SUN_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 45;
                    List<SUN_GetAllCurrListResult> _lst = new List<SUN_GetAllCurrListResult>();
                    _lst = _dc.SUN_GetAllCurrList().ToList();
                    if (_lst.Any()) {
                        _rp.Data = _lst.Select(s => s.CastWithPropertyNames<GetAllCurrListDataModel>()).ToList();
                    }

                }

            } catch (Exception _ex) {
                _rp.code = "999";
                _rp.msg = _ex.Message;
            }


            return _rp;
        }
        #endregion "18.10"

        #region "18.11"
        /// <summary>
        ///18.11 Get AgentList By UpLvlAgentCodeIn 取得下線戶口List
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentListByUpLvlAgentCodeInRp GetAgentListByUpLvlAgentCodeIn(GetAgentListByUpLvlAgentCodeInRt pRt) {
            GetAgentListByUpLvlAgentCodeInRp _rp = new GetAgentListByUpLvlAgentCodeInRp();
            _rp.code = "0";
            if (string.IsNullOrEmpty(pRt.LvlAgentCodeIn)) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    using (SUN_SUNERPDataContext _dc = new SUN_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        List<SUN_GetAgentListByUpLvlAgentCodeInResult> _lst = new List<SUN_GetAgentListByUpLvlAgentCodeInResult>();
                        _lst = _dc.SUN_GetAgentListByUpLvlAgentCodeIn(pRt.LvlAgentCodeIn).ToList();
                        if (_lst.Any()) {
                            _rp.Data = _lst.Select(s => s.CastWithPropertyNames<GetAgentListByUpLvlAgentCodeInDataModel>()).ToList();
                        }

                    }

                } catch (Exception _ex) {
                    _rp.code = "999";
                    _rp.msg = _ex.Message;
                }
            }

            return _rp;
        }

        #endregion "18.11"

        #region "18.12"
        public CheckForSetAgentProfileDownConditionSetRp CheckForSetAgentProfileDownConditionSet(CheckForSetAgentProfileDownConditionSetRt pRt) {
            CheckForSetAgentProfileDownConditionSetRp _rp = new CheckForSetAgentProfileDownConditionSetRp();
            _rp.code = "0";
            //check param
            if (string.IsNullOrEmpty(pRt.AgentProfileDownConditionSetData[0].AgentCodeIn)) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            }
            BaseJsonModel _baseJsonModel = new BaseJsonModel() {
                TestMode = "",
                NonceToken = "",
                LastUpdDT = ""
            };
            int? _errCode = 0;
            string _errMsg = "";

            try {
                using (SUN_SUNERPDataContext _dc = new SUN_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 45;
                    string _pBaseJson = string.Empty;
                    string _pJson = string.Empty;
                    _pBaseJson = JsonConvert.SerializeObject(_baseJsonModel);
                    _pJson = JsonConvert.SerializeObject(pRt.AgentProfileDownConditionSetData);
                    _dc.SUN_CheckForSetAgentProfileDownConditionSet(_pBaseJson, _pJson, ref _errCode, ref _errMsg);
                    if (_errCode != 0) {
                        _rp.code = Convert.ToString(_errCode);
                        _rp.msg = _errMsg;
                    } else {
                        _rp.msg = "OK";
                    }
                }
            } catch (Exception _ex) {
                _rp.code = "999";
                _rp.msg = _ex.Message;
            }
            return _rp;

        }
        #endregion
    }
}