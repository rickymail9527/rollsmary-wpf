using RollsMary.Marketing.Data;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Model;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models.Chart;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Marketing.Helpers {
    public class ChartDbUtil {
        public static List<ChartPieModel> GetChartPieDataList<T>(List<T> pDataList, MDChartGroupType pGroupType = MDChartGroupType.ForeignTourCnt, MDChartGroupPercentBy pPercentBy = MDChartGroupPercentBy.GroupAgentCnt, bool pIsNotDataLoadDefaultData = false) {
            bool _isHadData = true;
            bool _isV2 = false;
            decimal _totalValue = 0;
            decimal _percentValue = 0;
            string _pointName = string.Empty;
            string _agentList = string.Empty;
            Dictionary<string, List<GetMD_AgentDataAnalysisV2Result>> _summaryList;


            List<ChartPieModel> _pieList = new List<ChartPieModel>();

            if (pDataList == null || pDataList.Count() == 0) {
                _isHadData = false;
            }

            if (pDataList is List<GetMD_AgentDataAnalysisResult> || pDataList is List<GetMD_AgentDataAnalysisV2Result>) {
                List<GetMD_AgentDataAnalysisV2Result> _dataList = new List<GetMD_AgentDataAnalysisV2Result>();
                _isV2 = pDataList is List<GetMD_AgentDataAnalysisV2Result>;
                MDChartGroupType _tmpGroupType = pGroupType;

                //AccountStructure Type Change
                if (pGroupType == MDChartGroupType.AccountMainStructure_Summary || pGroupType == MDChartGroupType.AccountMainStructureV2_Summary || pGroupType == MDChartGroupType.AccountMainStructureV2_Active || pGroupType == MDChartGroupType.AccountMainStructureV2_Inactive) {
                    pGroupType = MDChartGroupType.AccountMainStructure;
                }

                //Location Type Change
                if (pGroupType == MDChartGroupType.LocationSummary || pGroupType == MDChartGroupType.LocationMacau || pGroupType == MDChartGroupType.LocationPhilippines || pGroupType == MDChartGroupType.LocationKorea || pGroupType == MDChartGroupType.LocationAustralia || pGroupType == MDChartGroupType.LocationVietnam || pGroupType == MDChartGroupType.LocationForeign
                    || pGroupType == MDChartGroupType.WorkingStatus || pGroupType == MDChartGroupType.WorkingStatusActive || pGroupType == MDChartGroupType.WorkingStatusInactive
                    ) {
                    pGroupType = MDChartGroupType.Location;
                }



                if (pGroupType == MDChartGroupType.TotalRollingCNY || pGroupType == MDChartGroupType.TotalRollingOperate || pGroupType == MDChartGroupType.TotalRollingTelebet
                    ) {
                    pGroupType = MDChartGroupType.TotalRolling;
                }



                if (_isV2)
                    _dataList = (pDataList as List<GetMD_AgentDataAnalysisV2Result>).Where(p => p.wGroupType == pGroupType.ToString()).OrderBy(p => p.wSeqNo).ToList();
                else {
                    pDataList.ForEach(p => _dataList.Add(p.CastWithPropertyNames<GetMD_AgentDataAnalysisV2Result>()));
                    _dataList = _dataList.Where(p => p.wGroupType == pGroupType.ToString()).OrderBy(p => p.wSeqNo).ToList();
                }

                if (_dataList == null || _dataList.Count() == 0 || (_dataList.Where(r => r.wGroupAgentCnt != 0).Count() <= 0 && _dataList.Where(r => r.wGroupAmtHKD != 0).Count() <= 0)) {
                    _isHadData = false;
                }

                pGroupType = _tmpGroupType;

                if (!_isHadData) {
                    if (pIsNotDataLoadDefaultData) {
                        _dataList = new List<GetMD_AgentDataAnalysisV2Result>();
                        ChartDbDemoRepository.GetMD_AgentDataAnalysis().Where(p => p.wGroupType == pGroupType.ToString()).OrderByDescending(p => p.wOrder).ToList().ForEach(p => _dataList.Add(p.CastWithPropertyNames<GetMD_AgentDataAnalysisV2Result>()));
                        foreach (var item in _dataList) {
                            item.wGroupAgentCnt = 0;
                            item.wGroupAmtHKD = 0;
                            item.wGroupPercent = 0;
                            item.wGroupOtherAmtHKD = 0;
                            item.wGroupOtherCnt = 0;
                        }
                    } else {
                        return _pieList;
                    }
                }

                switch (pGroupType) {
                    /*
                     類型1：                 
                      ●澳門
                      20%,80戶
                      21，6000(萬） 
                      1.業績->地區分佈,2.業績->產品分佈
                     */
                    case MDChartGroupType.Area:
                    case MDChartGroupType.Product:
                    case MDChartGroupType.AreaMacauProduct:
                    case MDChartGroupType.AreaManilaProduct:
                    case MDChartGroupType.AreaOversea:
                    case MDChartGroupType.AreaOverseaProduct:
                    case MDChartGroupType.AllCountHead:
                    case MDChartGroupType.AllAgent:
                    case MDChartGroupType.AllGamblers:
                    case MDChartGroupType.AllCreditAccount:
                    case MDChartGroupType.AgentCredit:
                    case MDChartGroupType.GamblersCredit:
                        switch (pPercentBy) {
                            case MDChartGroupPercentBy.GroupAgentCnt:
                                _totalValue = _dataList.Sum(s => s.wGroupAgentCnt ?? 0);
                                break;
                            case MDChartGroupPercentBy.GroupAmt:
                                _totalValue = _dataList.Sum(s => s.wGroupAmtHKD ?? 0);
                                break;
                            default:
                                break;
                        }

                        _dataList.ForEach(t => _pieList.Add(new ChartPieModel() {
                            wPercent = (_totalValue == 0) ? 1 : ((pPercentBy == MDChartGroupPercentBy.GroupAgentCnt) ? (t.wGroupAgentCnt ?? 0) : (t.wGroupAmtHKD ?? 0)),
                            wPointName = t.wGroupName,
                            wSubDesc = (pPercentBy == MDChartGroupPercentBy.GroupAgentCnt) ? (string.Format("{0:P0} , {1}{2}", (_totalValue == 0) ? 0 : ((pPercentBy == MDChartGroupPercentBy.GroupAgentCnt) ? t.wGroupAgentCnt : t.wGroupAmtHKD) / _totalValue, t.wGroupAgentCnt, Lang.wGroupAgentCnt))
                            : (string.Format("{0}({1})", Func.GetValueByBase(t.wGroupAmtHKD).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT), Lang.global_txtTenk)),
                            wGroupTypeCode = pGroupType + "_" + (t.wGroupCode ?? "").ToUpper(),
                            wGroupAgentList = _isV2 ? t.wGroupAgentList : string.Empty
                        }));
                        break;
                    /*
                    類型2：
                    ●現金
                    40%
                    16戶
                     */

                    case MDChartGroupType.CurYearMthPlaceIn:
                    case MDChartGroupType.CreditPlaceIn:
                    case MDChartGroupType.CashAndMarkerPlaceIn:
                    case MDChartGroupType.TripType:
                    case MDChartGroupType.PlaceInGift:
                    case MDChartGroupType.PlaceInRecord:
                    case MDChartGroupType.Overdue:
                    case MDChartGroupType.DayPass:
                    case MDChartGroupType.RollingRatio:
                    case MDChartGroupType.NewCreditAgentUsage:
                    case MDChartGroupType.RollingCashAndMarker:
                    case MDChartGroupType.ContactTypeAgentCnt:
                    case MDChartGroupType.AccountMainStructure:
                    case MDChartGroupType.AllAccount:
                    case MDChartGroupType.AccountMainStructureV2_Active:
                    case MDChartGroupType.AccountMainStructureV2_Inactive:
                    case MDChartGroupType.AgentChange:
                    case MDChartGroupType.LocationMacau:
                    case MDChartGroupType.LocationPhilippines:
                    case MDChartGroupType.LocationKorea:
                    case MDChartGroupType.LocationAustralia:
                    case MDChartGroupType.LocationVietnam:
                    case MDChartGroupType.LocationForeign:
                    case MDChartGroupType.NoOfDays:
                        _totalValue = _dataList.Sum(s => s.wGroupAgentCnt ?? 0);
                        _dataList.ForEach(t => _pieList.Add(new ChartPieModel() {
                            wPercent = (_totalValue == 0) ? (1 / (decimal)_dataList.Count()) : ((t.wGroupAgentCnt ?? 0) / _totalValue),
                            wPointName = t.wGroupName,
                            wSubDesc = string.Format("{0:P0}, {1}{2}," + Environment.NewLine + "{3}{4}", (_totalValue == 0) ? 0 : (t.wGroupAgentCnt / _totalValue), t.wGroupAgentCnt, Lang.wGroupAgentCnt,
                               t.wGroupAmtHKD > 0 ? (t.wGroupAmtHKD ?? 0 / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) : "0", Lang.txt10K
                            ),
                            wGroupTypeCode = pGroupType + "_" + (t.wGroupCode ?? "").ToUpper(),
                            wGroupAgentList = _isV2 ? (t.wGroupAgentList ?? "") : string.Empty
                        }));
                        break;

                    case MDChartGroupType.ContactAgentCnt:
                    case MDChartGroupType.Credit:
                        _totalValue = _dataList.Sum(s => s.wGroupAgentCnt ?? 0);
                        _dataList.ForEach(t => _pieList.Add(new ChartPieModel() {
                            wPercent = (_totalValue == 0) ? 1 : (t.wGroupAgentCnt ?? 0),
                            //wPointFirstName = Regex.Split(t.wGroupName, ",").FirstOrDefault(),
                            //wPointSecondName = Regex.Split(t.wGroupName, ",").Count() > 1 ? Regex.Split(t.wGroupName, ",").LastOrDefault() : null,
                            wPointName = t.wGroupName.Contains(";") ? t.wGroupName.Split(',')[0] + Environment.NewLine + t.wGroupName.Split(',')[1] : t.wGroupName,
                            wSubDesc = string.Format("{0:P0},{1}{2}", (_totalValue == 0) ? 0 : (t.wGroupAgentCnt / _totalValue), t.wGroupAgentCnt, Lang.wGroupAgentCnt),
                            wGroupTypeCode = pGroupType + "_" + (t.wGroupCode ?? "").ToUpper(),
                            wGroupAgentList = _isV2 ? (t.wGroupAgentList ?? "") : string.Empty
                        }));
                        break;
                    case MDChartGroupType.AccountMainStructure_Summary:
                        _totalValue = _dataList.Sum(s => s.wGroupAgentCnt ?? 0);
                        _summaryList = new Dictionary<string, List<GetMD_AgentDataAnalysisV2Result>>();
                        foreach (MDChartAccounStructureSummaryType _item in Enum.GetValues(typeof(MDChartAccounStructureSummaryType))) {
                            _summaryList.Add(_item.ToString(), new List<GetMD_AgentDataAnalysisV2Result>());
                        }

                        _summaryList[MDChartAccounStructureSummaryType.Active.ToString()] = _dataList.Where(s => s.wGroupCode == "Account_Main_Structure_Active" || s.wGroupCode == "Account_Main_Structure_Credit" || s.wGroupCode == "Account_Main_Structure_Boss_Special").ToList();
                        _summaryList[MDChartAccounStructureSummaryType.BlackList.ToString()] = _dataList.Where(s => s.wGroupCode == "Account_Main_Structure_BlackList").ToList();
                        _summaryList[MDChartAccounStructureSummaryType.Inactive.ToString()] = _dataList.Where(s => s.wGroupCode == "Account_Main_Structure_Inactive" || s.wGroupCode == "Account_Main_Structure_Inactive_NoReturn" || s.wGroupCode == "Account_Main_Structure_Inactive_StopM").ToList();

                        foreach (string Key in _summaryList.Keys) {
                            if (_summaryList[Key] != null && _summaryList[Key].Count() > 0) {
                                _percentValue = _summaryList[Key].Sum(s => s.wGroupAgentCnt ?? 0);

                                switch ((MDChartAccounStructureSummaryType)Enum.Parse(typeof(MDChartAccounStructureSummaryType), Key)) {
                                    case MDChartAccounStructureSummaryType.Active:
                                        _pointName = Lang.typeStatus_A;
                                        break;
                                    case MDChartAccounStructureSummaryType.BlackList:
                                        _pointName = Lang.txtBadDebt;
                                        break;
                                    case MDChartAccounStructureSummaryType.Inactive:
                                        _pointName = Lang.typeStatus_I;
                                        break;
                                }

                                _pieList.Add(new ChartPieModel() {
                                    wPercent = (_totalValue == 0) ? 1 : _percentValue,
                                    wPointName = _pointName,
                                    wSubDesc = string.Format("{0:P0}, {1}{2}", (_totalValue == 0) ? 0 : _percentValue / _totalValue, _percentValue, Lang.wGroupAgentCnt),
                                    wGroupTypeCode = "Account_Main_Structure_SummaryV2_" + Key
                                });
                            }
                        }

                        break;
                    case MDChartGroupType.AccountMainStructureV2_Summary:
                        _summaryList = new Dictionary<string, List<GetMD_AgentDataAnalysisV2Result>>();
                        foreach (MDChartAccounStructureSummaryType _item in Enum.GetValues(typeof(MDChartAccounStructureSummaryType))) {
                            _summaryList.Add(_item.ToString(), new List<GetMD_AgentDataAnalysisV2Result>());
                        }

                        _summaryList[MDChartAccounStructureSummaryType.Active.ToString()] = _dataList.Where(s => s.wGroupCode == "Active_NoCredit" || s.wGroupCode == "Credit_Active" || s.wGroupCode == "Credit_InActive" || s.wGroupCode == "Boss_Special_Credit_Active" || s.wGroupCode == "Boss_Special_Credit_InActive" || s.wGroupCode == "Boss_Special_NoCredit_Active" || s.wGroupCode == "Boss_Special_NoCredit_InActive").ToList();
                        _summaryList[MDChartAccounStructureSummaryType.BlackList.ToString()] = _dataList.Where(s => s.wGroupCode == "BlackList").ToList();
                        _summaryList[MDChartAccounStructureSummaryType.Inactive.ToString()] = _dataList.Where(s => s.wGroupCode == "Inactive" || s.wGroupCode == "Inactive_NoReturn").ToList();

                        _totalValue = _dataList.Sum(s => s.wGroupAgentCnt ?? 0);

                        foreach (string Key in _summaryList.Keys) {
                            if (_summaryList[Key] != null) {// && _summaryList[Key].Count() > 0) {
                                _percentValue = _summaryList[Key].Sum(s => s.wGroupAgentCnt ?? 0);

                                if (_percentValue > 0) {
                                    _agentList = _summaryList[Key].Select(s => s.wGroupAgentList).Aggregate((current, next) => current + "," + next) ?? string.Empty;
                                    _agentList = string.Join(",", _agentList.Split(',').Distinct()).Trim(',');
                                }

                                switch ((MDChartAccounStructureSummaryType)Enum.Parse(typeof(MDChartAccounStructureSummaryType), Key)) {
                                    case MDChartAccounStructureSummaryType.Active:
                                        _pointName = Lang.typeStatus_A;
                                        break;
                                    case MDChartAccounStructureSummaryType.BlackList:
                                        _pointName = Lang.txtBadDebt;
                                        break;
                                    case MDChartAccounStructureSummaryType.Inactive:
                                        _pointName = Lang.typeStatus_I;
                                        break;
                                }

                                _pieList.Add(new ChartPieModel() {
                                    wPercent = (_totalValue == 0) ? 1 : _percentValue,
                                    wPointName = _pointName,
                                    wSubDesc = string.Format("{0:P0}, {1}{2}", (_totalValue == 0) ? 0 : _percentValue / _totalValue, _percentValue, Lang.wGroupAgentCnt),
                                    wGroupTypeCode = "Account_Main_Structure_SummaryV2_" + Key,
                                    wGroupAgentList = _agentList
                                });
                            }
                        }

                        break;
                    case MDChartGroupType.LocationSummary:
                        _summaryList = new Dictionary<string, List<GetMD_AgentDataAnalysisV2Result>>();
                        _totalValue = _dataList.Sum(s => s.wGroupAgentCnt ?? 0);


                        foreach (MDChartLocationSummaryType _item in Enum.GetValues(typeof(MDChartLocationSummaryType))) {
                            if (_item != MDChartLocationSummaryType.None)
                                _summaryList.Add(_item.ToString(), _dataList.Where(s => s.wGroupCode.Contains(_item.ToString())).ToList());
                        }

                        foreach (string Key in _summaryList.Keys) {
                            if (_summaryList[Key] != null) {// && _summaryList[IOURtnRatioKey].Count() > 0) {
                                _percentValue = _summaryList[Key].Sum(s => s.wGroupAgentCnt ?? 0);
                                if (_percentValue > 0) {
                                    _agentList = _summaryList[Key].Select(s => s.wGroupAgentList).Aggregate((current, next) => current + "," + next) ?? string.Empty;
                                    _agentList = string.Join(",", _agentList.Split(',').Distinct()).Trim(',');
                                }
                                _pointName = Utils.GetLangByKey("txt" + Key);

                                _pieList.Add(new ChartPieModel() {
                                    wPercent = (_totalValue == 0) ? 1 : _percentValue,
                                    wPointName = _pointName,
                                    wSubDesc = string.Format("{0:P0}, {1}{2}", (_totalValue == 0) ? 0 : _percentValue / _totalValue, _percentValue, Lang.wGroupAgentCnt),
                                    wGroupTypeCode = MDChartGroupType.Location.ToString() + Key,
                                    wGroupAgentList = _agentList
                                });
                            }
                        }

                        break;

                    case MDChartGroupType.WorkingStatus:
                        _summaryList = new Dictionary<string, List<GetMD_AgentDataAnalysisV2Result>>();
                        _totalValue = _dataList.Sum(s => s.wGroupAgentCnt ?? 0);

                        //if (_totalValue > 0)
                        foreach (MDChartWorkingStatusType _item in Enum.GetValues(typeof(MDChartWorkingStatusType))) {
                            // if (_item != MDChartLocationSummaryType.None)
                            _summaryList.Add(_item.ToString(), _dataList.Where(s => s.wGroupCode.Contains(_item.ToString())).ToList());
                        }

                        foreach (string Key in _summaryList.Keys) {
                            if (_summaryList[Key] != null) {//&& _summaryList[Key].Count() > 0) {
                                _percentValue = _summaryList[Key].Sum(s => s.wGroupAgentCnt ?? 0);
                                if (_percentValue > 0) {
                                    _agentList = _summaryList[Key].Select(s => s.wGroupAgentList).Aggregate((current, next) => current + "," + next) ?? string.Empty;
                                    _agentList = string.Join(",", _agentList.Split(',').Distinct()).Trim(',');
                                }
                                _pointName = Utils.GetLangByKey("txt" + Key);

                                _pieList.Add(new ChartPieModel() {
                                    wPercent = (_totalValue == 0) ? 1 : _percentValue,
                                    wPointName = _pointName,
                                    wSubDesc = string.Format("{0:P0}, {1}{2}", (_totalValue == 0) ? 0 : _percentValue / _totalValue, _percentValue, Lang.wGroupAgentCnt),
                                    wGroupTypeCode = MDChartGroupType.WorkingStatus.ToString() + Key,
                                    wGroupAgentList = _agentList
                                });
                            }
                        }

                        break;
                    case MDChartGroupType.TotalRolling:

                        _summaryList = new Dictionary<string, List<GetMD_AgentDataAnalysisV2Result>>();
                        _totalValue = _dataList.Sum(s => s.wGroupAgentCnt ?? 0);// + _dataList.Sum(s => s.wGroupOtherCnt ?? 0);

                        foreach (MDChartProductSpreadType _item in Enum.GetValues(typeof(MDChartProductSpreadType))) {
                            // if (_item != MDChartLocationSummaryType.None)
                            _summaryList.Add(_item.ToString(), _dataList.Where(s => s.wGroupCode.Contains(_item.ToString())).ToList());
                        }

                        foreach (string Key in _summaryList.Keys) {
                            if (_summaryList[Key] != null) {//&& _summaryList[Key].Count() > 0) {
                                _percentValue = _summaryList[Key].Sum(s => s.wGroupAgentCnt ?? 0);//+ _summaryList[Key].Sum(s => s.wGroupOtherCnt ?? 0);
                                if (_percentValue > 0) {
                                    _agentList = _summaryList[Key].Select(s => s.wGroupAgentList).Aggregate((current, next) => current + "," + next) ?? string.Empty;
                                    _agentList = _agentList + "," + _summaryList[Key].Select(s => s.wGroupOtherAgentList).Aggregate((current, next) => current + "," + next) ?? string.Empty;
                                    _agentList = string.Join(",", _agentList.Split(',').Distinct()).Trim(',');
                                }
                                _pointName = Utils.GetLangByKey("txt" + Key);

                                _pieList.Add(new ChartPieModel() {
                                    wPercent = (_totalValue == 0) ? 1 : _percentValue,
                                    wPointName = _pointName,
                                    wSubDesc = string.Format("{0:P0}, {1}{2}", (_totalValue == 0) ? 0 : _percentValue / _totalValue, _percentValue, Lang.wGroupAgentCnt),
                                    wGroupTypeCode = MDChartGroupType.TotalRolling.ToString() + Key,
                                    wGroupAgentList = _agentList
                                });
                            }
                        }

                        break;

                    //case MDChartGroupType.TotalRollingCash:
                    case MDChartGroupType.TotalRollingCNY:
                    //case MDChartGroupType.TotalRollingMarker:
                    case MDChartGroupType.TotalRollingOperate:
                    case MDChartGroupType.TotalRollingTelebet:

                        _totalValue = _dataList.FirstOrDefault().wGroupAgentCnt ?? 0 + _dataList.FirstOrDefault().wGroupOtherCnt ?? 0;

                        _percentValue = (_totalValue == 0) ? 1 : _dataList.FirstOrDefault().wGroupAgentCnt ?? 0;
                        _agentList = _dataList.Select(s => s.wGroupAgentList).Aggregate((current, next) => current + "," + next) ?? string.Empty;
                        _agentList = string.Join(",", _agentList.Split(',').Distinct()).Trim(',');
                        _pieList.Add(new ChartPieModel() {
                            wPercent = _percentValue,
                            wPointName = Lang.txtInUsed,
                            wSubDesc = string.Format("{0}{1}, {2:P0}," + Environment.NewLine + "{3}{4}", _percentValue, Lang.wGroupAgentCnt, (_totalValue == 0) ? 0 : _percentValue / _totalValue, (_dataList.Where(x => x.wGroupCode.Contains(pGroupType.ToString())).FirstOrDefault().wGroupAmtHKD ?? 0 / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT), Lang.txt10K),
                            wGroupTypeCode = pGroupType + "_" + "USED",
                            wGroupAgentList = _agentList
                        });

                        _percentValue = (_totalValue == 0) ? 1 : _dataList.FirstOrDefault().wGroupOtherCnt ?? 0;
                        _agentList = _dataList.Select(s => s.wGroupOtherAgentList).Aggregate((current, next) => current + "," + next) ?? string.Empty;
                        _agentList = string.Join(",", _agentList.Split(',').Distinct()).Trim(',');
                        _pieList.Add(new ChartPieModel() {
                            wPercent = _percentValue,
                            wPointName = Lang.txtNotUsed,
                            wSubDesc = string.Format("{0}{1}, {2:P0}," + Environment.NewLine + "{3}{4}", _percentValue, Lang.wGroupAgentCnt, (_totalValue == 0) ? 0 : _percentValue / _totalValue, (_dataList.Where(x => x.wGroupCode.Contains(pGroupType.ToString())).FirstOrDefault().wGroupAmtHKD ?? 0 / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT), Lang.txt10K),
                            wGroupTypeCode = pGroupType + "_" + "NOTUSE",
                            wGroupAgentList = _agentList
                        });


                        break;

                    case MDChartGroupType.New_Credit:

                        _summaryList = new Dictionary<string, List<GetMD_AgentDataAnalysisV2Result>>();
                        _totalValue = _dataList.Sum(s => s.wGroupAgentCnt ?? 0);

                        foreach (MDChartNewCreditType _item in Enum.GetValues(typeof(MDChartNewCreditType))) {
                            // if (_item != MDChartLocationSummaryType.None)
                            _summaryList.Add(_item.ToString(), _dataList.Where(s => s.wGroupCode.Contains(_item.ToString())).ToList());
                        }

                        foreach (string Key in _summaryList.Keys) {
                            if (_summaryList[Key] != null && _summaryList[Key].Count() > 0) {
                                _percentValue = _summaryList[Key].Sum(s => s.wGroupAgentCnt ?? 0);
                                _agentList = _summaryList[Key].Select(s => s.wGroupAgentList).Aggregate((current, next) => current + "," + next) ?? string.Empty;
                                _agentList = string.Join(",", _agentList.Split(',').Distinct()).Trim(',');

                                _pointName = Utils.GetLangByKey("txt" + Key);

                                _pieList.Add(new ChartPieModel() {
                                    wPercent = (_totalValue == 0) ? 1 : _percentValue,
                                    wPointName = _pointName,
                                    wSubDesc = string.Format("{0}{1}, " + Environment.NewLine + "{2}" + Environment.NewLine + " {3:P0}", _percentValue, Lang.wGroupAgentCnt,
                                                                                        (Key == "NoCredit") ? (_percentValue / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.txt10K + " , " : "",
                                                                                        (_totalValue == 0) ? 0 : _percentValue / _totalValue),
                                    wGroupTypeCode = MDChartGroupType.New_Credit.ToString() + Key,
                                    wGroupAgentList = _agentList
                                });
                            }
                        }

                        break;
                    case MDChartGroupType.Appointment:

                        _summaryList = new Dictionary<string, List<GetMD_AgentDataAnalysisV2Result>>();
                        _totalValue = _dataList.Sum(s => s.wGroupAgentCnt ?? 0);

                        foreach (MDChartAppiontmentType _item in Enum.GetValues(typeof(MDChartAppiontmentType))) {
                            // if (_item != MDChartLocationSummaryType.None)
                            _summaryList.Add(_item.ToString(), _dataList.Where(s => s.wGroupCode.Contains(_item.ToString())).ToList());
                        }

                        foreach (string Key in _summaryList.Keys) {
                            if (_summaryList[Key] != null && _summaryList[Key].Count() > 0) {
                                _percentValue = _summaryList[Key].Sum(s => s.wGroupAgentCnt ?? 0);
                                _agentList = _summaryList[Key].Select(s => s.wGroupAgentList).Aggregate((current, next) => current + "," + next) ?? string.Empty;
                                _agentList = string.Join(",", _agentList.Split(',').Distinct()).Trim(',');

                                _pointName = Utils.GetLangByKey("txt" + Key);

                                _pieList.Add(new ChartPieModel() {
                                    wPercent = (_totalValue == 0) ? 1 : _percentValue,
                                    wPointName = _pointName,
                                    wSubDesc = string.Format("{0}{1}, {2}{3}," + Environment.NewLine + "{4:P0}", _dataList.Where(x => x.wGroupCode.Contains(Key)).FirstOrDefault().wGroupAmtHKD, Lang.txtTimes,
                                                                                        _percentValue, Lang.wGroupAgentCnt,
                                                                                        (_totalValue == 0) ? 0 : _percentValue / _totalValue),
                                    wGroupTypeCode = MDChartGroupType.Appointment.ToString() + Key,
                                    wGroupAgentList = _agentList
                                });
                            }
                        }

                        break;


                    case MDChartGroupType.IOURtnRatio:
                        _totalValue = _dataList.Sum(x => x.wGroupAgentCnt) ?? 0;
                        foreach (var item in _dataList) {

                            _pieList.Add(new ChartPieModel() {
                                wPercent = _totalValue > 0 ? item.wGroupPercent : 25,
                                wPointName = item.wGroupName,
                                wSubDesc = string.Format("{0}" + Environment.NewLine + "{1}," + Environment.NewLine + "{2}{3}",
                                                                                ((item.wGroupAmtHKD ?? 0) / 100000000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.txt10M,
                                                                                item.wGroupPercent.ToString(ConstantString.STR_PERCENT_FORMAT_SHORT),
                                                                                 item.wGroupAgentCnt,
                                                                                 Lang.wGroupAgentCnt),
                                wGroupTypeCode = pGroupType + item.wGroupCode


                            });


                        }



                        break;


                    case MDChartGroupType.Dinner:
                        _totalValue = _dataList.Sum(x => x.wGroupAgentCnt) ?? 0;
                        foreach (var item in _dataList) {

                            _pieList.Add(new ChartPieModel() {
                                wPercent = _totalValue > 0 ? item.wGroupPercent : 20,
                                wPointName = item.wGroupName,
                                wSubDesc = string.Format("{0}{1} , {2}{3}", item.wGroupPercent,
                                    "%",
                                    item.wGroupAgentCnt,
                                    Lang.wGroupAgentCnt),
                                wGroupTypeCode = pGroupType + item.wGroupCode,
                                wGroupAgentList = item.wGroupAgentList ?? string.Empty
                            });

                        }

                        break;
                    case MDChartGroupType.Dating:

                        _totalValue = _dataList.Sum(x => x.wGroupAgentCnt) ?? 0;
                        foreach (var item in _dataList) {

                            _pieList.Add(new ChartPieModel() {
                                wPercent = _totalValue > 0 ? item.wGroupPercent : 14,
                                wPointName = item.wGroupName,
                                wSubDesc = string.Format("{0}{1} , {2}{3}", item.wGroupPercent,
                                    "%", item.wGroupAgentCnt,
                                    Lang.wGroupAgentCnt),
                                wGroupTypeCode = pGroupType + item.wGroupCode,
                                wGroupAgentList = item.wGroupAgentList ?? string.Empty
                            });
                        }


                        break;
                    case MDChartGroupType.MemberSpread:
                        foreach (var item in _dataList) {

                            _pieList.Add(new ChartPieModel() {
                                wPercent = item.wGroupPercent,
                                wPointName = item.wGroupName,
                                wSubDesc = string.Format("{0}{1}" + Environment.NewLine + "{2},",
                                                                                 item.wGroupAgentCnt,
                                                                                 Lang.wGroupAgentCnt,
                                                                                 item.wGroupPercent.ToString(ConstantString.STR_PERCENT_FORMAT_SHORT)
                                                                                  ),
                                wGroupTypeCode = item.wGroupCode + "_" + MDChartGroupType.MemberSpread.ToString(),
                                wGroupAgentList = item.wGroupAgentList



                            });


                        }

                        break;

                    case MDChartGroupType.ExcelPerfContactSummary:
                    case MDChartGroupType.NotStandardContactSummary:
                        _totalValue = _dataList.Sum(x => x.wGroupAgentCnt) ?? 0;
                        foreach (var item in _dataList) {

                            _pieList.Add(new ChartPieModel() {
                                wPercent = _totalValue > 0 ? item.wGroupPercent : 0,
                                wPointName = item.wGroupName,
                                wSubDesc = string.Format("{0}{1} , {2}", item.wGroupPercent,
                                    "%",
                                    item.wGroupAgentCnt),
                                wGroupTypeCode = pGroupType + item.wGroupCode,
                                wGroupAgentList = item.wGroupAgentList ?? string.Empty
                            });

                        }
                        break;
                    case MDChartGroupType.ExcelPerfContact:
                    case MDChartGroupType.ExcelPerfContact_DINNER:
                    case MDChartGroupType.ExcelPerfContact_MEETING:
                    case MDChartGroupType.NotStandardContact:
                    case MDChartGroupType.NotStandardContact_MEETING:
                    case MDChartGroupType.NotStandardContact_ENTERTAIN:
                        _totalValue = _dataList.Sum(x => x.wGroupAgentCnt) ?? 0;
                        foreach (var item in _dataList) {

                            _pieList.Add(new ChartPieModel() {
                                wPercent = _totalValue > 0 ? item.wGroupPercent : 0,
                                wPointName = item.wGroupName,
                                wSubDesc = string.Format("{0}{1} , {2}{3}", item.wGroupPercent,
                                    "%",
                                    item.wGroupAgentCnt,
                                    Lang.wGroupAgentCnt),
                                wGroupTypeCode = pGroupType + item.wGroupCode,
                                wGroupAgentList = item.wGroupAgentList ?? string.Empty
                            });

                        }
                        break;
                    case MDChartGroupType.APPOINTDINNER:
                        _summaryList = new Dictionary<string, List<GetMD_AgentDataAnalysisV2Result>>();
                        _totalValue = _dataList.Sum(s => s.wGroupAgentCnt ?? 0);

                        foreach (MDChartAppointDinner _item in Enum.GetValues(typeof(MDChartAppointDinner))) {
                            _summaryList.Add(_item.ToString(), _dataList.Where(s => s.wGroupCode == _item.ToString()).ToList());
                        }

                        foreach (string Key in _summaryList.Keys) {
                            if (_summaryList[Key] != null && _summaryList[Key].Count() > 0) {
                                _percentValue = _summaryList[Key].Sum(s => s.wGroupAgentCnt ?? 0);
                                _agentList = _summaryList[Key].Select(s => s.wGroupAgentList).Aggregate((current, next) => current + "," + next) ?? string.Empty;
                                _agentList = string.Join(",", _agentList.Split(',').Distinct()).Trim(',');

                                switch ((MDChartAppointDinner)Enum.Parse(typeof(MDChartAppointDinner), Key)) {
                                    case MDChartAppointDinner.FINISHED:
                                        _pointName = Lang.Action_Complete;
                                        break;
                                    case MDChartAppointDinner.UNFINISHED:
                                        _pointName = Lang.txtInComplete;
                                        break;
                                }

                                _pieList.Add(new ChartPieModel() {
                                    wPercent = (_totalValue == 0) ? 1 : _percentValue,
                                    wPointName = _pointName,
                                    wSubDesc = string.Format("{0:P0} " + Environment.NewLine + _pointName + "數: {1}",
                                    (_totalValue == 0) ? 0 : _percentValue / _totalValue,
                                    (_totalValue == 0) ? 1 : _percentValue
                                    ),
                                    wGroupTypeCode = MDChartGroupType.APPOINTDINNER.ToString() + Key,
                                    wGroupAgentList = _agentList
                                });
                            }
                        }

                        break;

                    default:
                        switch (pPercentBy) {
                            case MDChartGroupPercentBy.GroupAgentCnt:
                                _totalValue = _dataList.Sum(s => s.wGroupAgentCnt ?? 0);
                                break;
                            case MDChartGroupPercentBy.GroupAmt:
                                _totalValue = _dataList.Sum(s => s.wGroupAmtHKD ?? 0);
                                break;
                            default:
                                break;
                        }

                        _dataList.ForEach(t => _pieList.Add(new ChartPieModel() {
                            wPercent = (_totalValue == 0) ? 1 : ((pPercentBy == MDChartGroupPercentBy.GroupAgentCnt) ? (t.wGroupAgentCnt ?? 0) : (t.wGroupAmtHKD ?? 0)),
                            wPointName = t.wGroupName,
                            wSubDesc = string.Format("{0:P0}, {1}{2}", (_totalValue == 0) ? 0 : (t.wGroupAgentCnt / _totalValue), t.wGroupAgentCnt, Lang.wGroupAgentCnt),
                            wLastDesc = string.Format("{0}({1})", Func.GetValueByBase(t.wGroupAmtHKD).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT), Lang.global_txtTenk),
                            wGroupTypeCode = (t.wGroupCode ?? "").ToUpper(),
                            wGroupAgentList = _isV2 ? (t.wGroupAgentList ?? "") : string.Empty
                        }));
                        break;
                }
            } else if (pDataList is List<GetMD_AgentLocationDataAnalysisResult>) {
                List<GetMD_AgentLocationDataAnalysisResult> _dataList = pDataList as List<GetMD_AgentLocationDataAnalysisResult>;

                if (!_isHadData) {
                    if (pIsNotDataLoadDefaultData) {
                        _dataList = ChartDbDemoRepository.GetMD_AgentLocationDataAnalysis();
                        foreach (var item in _dataList) {
                            item.wGroupAgentCnt = 0;
                            item.wGroupOtherCnt = 0;
                        }
                    } else {
                        return _pieList;
                    }
                }

                _totalValue = _dataList.Sum(s => s.wGroupAgentCnt ?? 0);

                _dataList.ForEach(t => _pieList.Add(new ChartPieModel() {
                    wPercent = (_totalValue == 0) ? 1 : t.wGroupAgentCnt ?? 0,
                    wPointName = t.wGroupName,
                    wSubDesc = string.Format("{0:P0}, {1}{2}", (_totalValue == 0) ? 0 : t.wGroupAgentCnt / _totalValue, t.wGroupAgentCnt, Lang.wGroupAgentCnt),
                    wGroupTypeCode = (t.wGroupCode ?? "").ToUpper()
                }));
            }

            return _pieList;
        }

        public static List<ChartXYBarModel> GetXYBarDataList<T>(List<T> pDataList, MDChartGroupType pGroupType = MDChartGroupType.ForeignTourCnt, bool pIsBar2 = false, int wColorCnt = 0) {
            bool _isV2 = false;
            List<ChartXYBarModel> _barDataList = new List<ChartXYBarModel>();

            if (pDataList == null || pDataList.Count() == 0) {
                return _barDataList;
            }

            if (pDataList is List<GetMD_AgentDataAnalysisResult> || pDataList is List<GetMD_AgentDataAnalysisV2Result>) {
                List<GetMD_AgentDataAnalysisV2Result> _dataList = new List<GetMD_AgentDataAnalysisV2Result>();
                _isV2 = pDataList is List<GetMD_AgentDataAnalysisV2Result>;
                if (_isV2)
                    _dataList = (pDataList as List<GetMD_AgentDataAnalysisV2Result>).Where(p => p.wGroupType == pGroupType.ToString()).OrderBy(p => p.wSeqNo).ToList();
                else {
                    pDataList.ForEach(p => _dataList.Add(p.CastWithPropertyNames<GetMD_AgentDataAnalysisV2Result>()));
                    _dataList = _dataList.Where(p => p.wGroupType == pGroupType.ToString()).OrderBy(p => p.wSeqNo).ToList();
                }
                if (_dataList == null || _dataList.Count() == 0) {
                    return _barDataList;
                }

                switch (pGroupType) {
                    case MDChartGroupType.ForeignTourCnt:
                        _dataList.ForEach(s => _barDataList.Add(new ChartXYBarModel() {
                            wBarValue = s.wGroupOtherCnt ?? 0, //e.g.5團
                            wBarDesc = string.Format("{0}{1} ，{2}{3}", s.wGroupOtherCnt, Lang.wGroupOtherCnt, s.wGroupAgentCnt, Lang.wGroupAgentCnt),  //e.g.5團 ，2戶
                            wArgumentDesc = string.Format("{0}", s.wGroupName), //1月
                            wGroupTypeCode = (s.wGroupCode ?? "").ToUpper(),
                            wGroupAgentList = _isV2 ? (s.wGroupAgentList ?? "") : string.Empty
                        }));
                        break;
                    case MDChartGroupType.DemandAndComplaint:
                        if (!pIsBar2) {
                            _dataList.ForEach(s => _barDataList.Add(new ChartXYBarModel() {
                                wBarValue = s.wGroupOtherCnt ?? 0, //e.g.5團
                                wBarDesc = string.Format("{0}{1} ，{2}{3}", s.wGroupOtherCnt, Lang.wGroupOtherCnt, s.wGroupAgentCnt, Lang.wGroupAgentCnt),  //e.g.5團 ，2戶
                                wArgumentDesc = string.Format("{0}{1}", s.wGroupName, Lang.global_txtMonth) //1月
                            }));
                        } else {
                            //bar2
                            _dataList.ForEach(s => _barDataList.Add(new ChartXYBarModel() {
                                wBarValue = s.wGroupAgentCnt ?? 0, //e.g.5團
                                wBarDesc = string.Format("{0}{1} ，{2}{3}", s.wGroupOtherCnt, Lang.wGroupOtherCnt, s.wGroupAgentCnt, Lang.wGroupAgentCnt),  //e.g.5團 ，2戶
                                wArgumentDesc = string.Format("{0}{1}", s.wGroupName, Lang.global_txtMonth) //1月
                            }));
                        }

                        break;
                    case MDChartGroupType.ContactTypeCnt:
                        if (!pIsBar2) {
                            _dataList.ForEach(s => _barDataList.Add(new ChartXYBarModel() {
                                wBarValue = s.wGroupOtherCnt ?? 0, //e.g.5案
                                wBarDesc = string.Format("{0}{1} ，{2}{3}", s.wGroupAgentCnt, Lang.txtMDChartGroupOtherCnt_NotYet, s.wGroupOtherCnt, Lang.txtMDChartGroupOtherCnt_Solution),  //e.g.5未 ，2案
                                wArgumentDesc = string.Format("{0}", s.wGroupName), //1月
                                wGroupTypeCode = (s.wGroupCode ?? "").ToUpper(),
                                wGroupAgentList = _isV2 ? (s.wGroupAgentList ?? "") : string.Empty
                            }));
                        } else {
                            //bar2
                            _dataList.ForEach(s => _barDataList.Add(new ChartXYBarModel() {
                                wBarValue = s.wGroupAgentCnt ?? 0, //e.g.5案
                                wBarDesc = string.Format("{0}{1} ，{2}{3}", s.wGroupAgentCnt, Lang.txtMDChartGroupOtherCnt_NotYet, s.wGroupOtherCnt, Lang.txtMDChartGroupOtherCnt_Solution),  //e.g.5未 ，2案
                                wArgumentDesc = string.Format("{0}", s.wGroupName), //1月
                                wGroupTypeCode = (s.wGroupCode ?? "").ToUpper(),
                                wGroupAgentList = _isV2 ? (s.wGroupAgentList ?? "") : string.Empty
                            }));
                        }
                        break;
                    case MDChartGroupType.AgentComplaintCnt:
                        if (!pIsBar2) {
                            _dataList.ForEach(s => _barDataList.Add(new ChartXYBarModel() {
                                wBarValue = s.wGroupOtherCnt ?? 0, //e.g.5需
                                wBarDesc = string.Format("{0}{1}，{2}{3}", s.wGroupOtherCnt, Lang.txtMDChartGroupOtherCnt_Complain, s.wGroupAgentCnt, Lang.txtMDChartGroupOtherCnt_Request),  //e.g.5投 ，2需
                                wArgumentDesc = string.Format("{0}", s.wGroupName), //1月
                                wGroupTypeCode = (s.wGroupCode ?? "").ToUpper(),
                                wGroupAgentList = _isV2 ? (s.wGroupAgentList ?? "") : string.Empty
                            }));
                        } else {
                            //bar2
                            _dataList.ForEach(s => _barDataList.Add(new ChartXYBarModel() {
                                wBarValue = s.wGroupAgentCnt ?? 0, //e.g.5需
                                wBarDesc = string.Format("{0}{1}，{2}{3}", s.wGroupOtherCnt, Lang.txtMDChartGroupOtherCnt_Complain, s.wGroupAgentCnt, Lang.txtMDChartGroupOtherCnt_Request),  //e.g.5投 ，2需
                                wArgumentDesc = string.Format("{0}", s.wGroupName), //1月
                                wGroupTypeCode = (s.wGroupCode ?? "").ToUpper(),
                                wGroupAgentList = _isV2 ? (s.wGroupAgentList ?? "") : string.Empty
                            }));
                        }
                        break;
                    case MDChartGroupType.NewCreditAgentCnt:
                        if (!pIsBar2) {
                            _dataList.ForEach(s => _barDataList.Add(new ChartXYBarModel() {
                                wBarValue = s.wGroupOtherCnt ?? 0 - s.wGroupAgentCnt ?? 0, //e.g.5戶
                                wBarDesc = s.wGroupAgentCnt <= 0 ? string.Format("{0}{1}", s.wGroupOtherCnt, Lang.txtMDChartGroupOtherCnt_AgentCnt) : string.Format("{0}{1} ，{2}{3}", s.wGroupAgentCnt, Lang.txtMDChartGroupOtherCnt_New, s.wGroupOtherCnt, Lang.txtMDChartGroupOtherCnt_AgentCnt),  //e.g.5新 ，2戶
                                wArgumentDesc = string.Format("{0}", s.wGroupName), //1月
                                wGroupTypeCode = (s.wGroupCode ?? "").ToUpper(),
                                wGroupAgentList = _isV2 ? (s.wGroupOtherAgentList ?? "") : string.Empty
                            }));
                        } else {
                            //bar2
                            _dataList.ForEach(s => _barDataList.Add(new ChartXYBarModel() {
                                wBarValue = s.wGroupAgentCnt ?? 0, //e.g.5戶
                                wBarDesc = s.wGroupAgentCnt <= 0 ? string.Format("{0}{1}", s.wGroupOtherCnt, Lang.txtMDChartGroupOtherCnt_AgentCnt) : string.Format("{0}{1} ，{2}{3}", s.wGroupAgentCnt, Lang.txtMDChartGroupOtherCnt_New, s.wGroupOtherCnt, Lang.txtMDChartGroupOtherCnt_AgentCnt),  //e.g.5新 ，2戶
                                wArgumentDesc = string.Format("{0}", s.wGroupName), //1月
                                wGroupTypeCode = (s.wGroupCode ?? "").ToUpper(),
                                wGroupAgentList = _isV2 ? (s.wGroupOtherAgentList ?? "") : string.Empty
                            }));
                        }
                        break;
                    case MDChartGroupType.IOURtnRatio:
                    case MDChartGroupType.TeamCompareRatio:
                        _dataList.ForEach(s => _barDataList.Add(new ChartXYBarModel() {
                            wBarValue = Convert.ToInt32(s.wGroupAmtHKD ?? 0),
                            wBarDesc = Convert.ToInt32(s.wGroupAmtHKD ?? 0).ToString(),
                            wArgumentDesc = string.Format("{0}", s.wGroupName),
                            wGroupTypeCode = (s.wGroupCode ?? "").ToUpper(),
                            wGroupAgentList = _isV2 ? (s.wGroupAgentList ?? "") : string.Empty
                        }));
                        break;

                    case MDChartGroupType.TeamCompare:
                        _dataList.ForEach(s => _barDataList.Add(new ChartXYBarModel() {
                            wBarValue = Convert.ToInt32(s.wGroupAmtHKD / 100000000 ?? 0),
                            wBarDesc = Convert.ToInt32(s.wGroupAmtHKD / 100000000 ?? 0).ToString(),
                            wArgumentDesc = string.Format("{0}", s.wGroupName),
                            wGroupTypeCode = (s.wGroupCode ?? "").ToUpper(),
                            //wGroupAgentList = _isV2 ? (s.wGroupAgentList ?? "") : string.Empty
                        }));
                        break;
                    case MDChartGroupType.TeamMemberCompare:
                        _dataList.ForEach(s => _barDataList.Add(new ChartXYBarModel() {
                            wBarValue = Convert.ToInt32(s.wGroupAmtHKD),
                            wBarDesc = (s.wGroupAmtHKD ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT),
                            wArgumentDesc = string.Format("{0}", s.wGroupName),
                            wGroupTypeCode = (s.wGroupCode ?? "").ToUpper(),
                            //wGroupAgentList = _isV2 ? (s.wGroupAgentList ?? "") : string.Empty
                        }));
                        break;

                    case MDChartGroupType.MemberSpread:
                        _dataList.ForEach(s => _barDataList.Add(new ChartXYBarModel() {
                            wBarValue = s.wGroupAgentCnt ?? 0,
                            wBarDesc = (s.wGroupAgentCnt ?? 0).ToString(),
                            wArgumentDesc = string.Format("{0}", s.wGroupName),
                            wGroupTypeCode = s.wGroupCode + "_" + MDChartGroupType.MemberSpread.ToString(),
                            wGroupAgentList = (s.wGroupCode ?? "")
                        }));
                        break;

                    case MDChartGroupType.ExcelPerfContact:
                    case MDChartGroupType.ExcelPerfContact_DINNER:
                    case MDChartGroupType.ExcelPerfContact_MEETING:
                    case MDChartGroupType.NotStandardContact:
                    case MDChartGroupType.NotStandardContact_MEETING:
                    case MDChartGroupType.NotStandardContact_ENTERTAIN:
                        _dataList.ForEach(s => _barDataList.Add(new ChartXYBarModel() {
                            wBarValue = Convert.ToInt32(s.wGroupAgentCnt ?? 0),
                            wBarDesc = string.Format("{0}{1}", Convert.ToInt32(s.wGroupAgentCnt ?? 0).ToString(), Lang.txtMDChartGroupOtherCnt_AgentCnt),
                            wArgumentDesc = string.Format("{0}", s.wGroupName),
                            wGroupTypeCode = (s.wGroupCode ?? "").ToUpper(),
                            wGroupTypeCode2 = (s.wGroupCode ?? "").ToUpper(),
                            wGroupAgentList = _isV2 ? (s.wGroupAgentList ?? "") : string.Empty
                        }));
                        break;



                    default:
                        if (!pIsBar2) {
                            _dataList.ForEach(s => _barDataList.Add(new ChartXYBarModel() {
                                wBarValue = s.wGroupOtherCnt ?? 0, //e.g.5團
                                wBarDesc = string.Format("{0}{1} ，{2}{3}", s.wGroupOtherCnt, Lang.wGroupOtherCnt, s.wGroupAgentCnt, Lang.txtMDChartGroupOtherCnt_AgentCnt),  //e.g.5團 ，2戶
                                wArgumentDesc = string.Format("{0}{1}", s.wGroupName, Lang.wMonth) //1月
                            }));
                        } else {
                            //bar2
                            _dataList.ForEach(s => _barDataList.Add(new ChartXYBarModel() {
                                wBarValue = s.wGroupAgentCnt ?? 0, //e.g.5團
                                wBarDesc = string.Format("{0}{1} ，{2}{3}", s.wGroupOtherCnt, Lang.wGroupOtherCnt, s.wGroupAgentCnt, Lang.txtMDChartGroupOtherCnt_AgentCnt),  //e.g.5團 ，2戶
                                wArgumentDesc = string.Format("{0}{1}", s.wGroupName, Lang.wMonth) //1月
                            }));
                        }
                        break;
                }
            } else if (pDataList is List<GetMD_AgentDataAnalysis_V2_Manage_MeetingResult>) {

                var _tempList = pDataList as List<GetMD_AgentDataAnalysis_V2_Manage_MeetingResult>;
                string _barDesc = string.Empty;
                int? _totalAgent = _tempList.Sum(x => x.wGroupAgentCnt);
                int? _sumOfAgent = 0;
                decimal _ratio = 0;


                //因為介面要每行唔同色..所以先加所有TYPE..
                foreach (var ColorGrp in _tempList.Where(q => q.wSecondGroupCode == "Y").GroupBy(g => g.wFirstGroupCode)) {
                    _barDataList.Add(GetNewChartXYBar(0, "", "", ColorGrp.FirstOrDefault().wFirstGroupCode + ColorGrp.FirstOrDefault().wSecondGroupCode, ""));
                }
                if (wColorCnt > 0 && _barDataList.Count < wColorCnt - 1) {//補充空缺
                    for (int i = _barDataList.Count; i < wColorCnt - 1; i++)
                        _barDataList.Add(new ChartXYBarModel() { wGroupTypeCode = "DUMMY_" + i });
                }
                _barDataList.Add(GetNewChartXYBar(0, "", "", _tempList.Where(q => q.wSecondGroupCode == "N").Select(s => s.wSecondGroupCode).FirstOrDefault(), ""));


                foreach (var firstGroup in _tempList.GroupBy(g => g.wFirstGroupCode)) { //Group by wFirstGroupCode (即棒形圖X軸上的每一條Bar為1 group)
                                                                                        // Group by wSecondGroupCode (多截棍的每一截為1 group, -->這裡是 有約見, 沒有約見)


                    GetMD_AgentDataAnalysis_V2_Manage_MeetingResult _Item_Y = firstGroup.Where(q => q.wSecondGroupCode == "Y").FirstOrDefault();
                    GetMD_AgentDataAnalysis_V2_Manage_MeetingResult _Item_N = firstGroup.Where(q => q.wSecondGroupCode == "N").FirstOrDefault();


                    _sumOfAgent = firstGroup.Sum(x => x.wGroupAgentCnt) ?? 0;


                    _ratio = _sumOfAgent == 0 ? 0 : (decimal)_Item_Y.wGroupAgentCnt / (decimal)_sumOfAgent;
                    _barDesc = string.Format("{0}: {1}\n{2}: {3:P0}\n{4}: {5}",
                        _Item_Y.wSecondGroupName, _Item_Y.wGroupAgentCnt ?? 0,
                        Lang.txtMDChartTeamIndividualRatio, _ratio,
                        Lang.txtMDChartTeamAgent, _sumOfAgent);
                    _barDataList.Add(GetNewChartXYBar(_Item_Y.wGroupAgentCnt ?? 0, _barDesc, wrapstring(_Item_Y.wFirstGroupName), _Item_Y.wFirstGroupCode + _Item_Y.wSecondGroupCode, _Item_Y.wGroupType + _Item_Y.wFirstGroupCode + "_" + _Item_Y.wSecondGroupCode, _Item_Y.wGroupAgentList));


                    _ratio = _sumOfAgent == 0 ? 0 : (decimal)_Item_N.wGroupAgentCnt / (decimal)_sumOfAgent;
                    _barDesc = string.Format("{0}: {1}\n{2}: {3:P0}\n{4}: {5}",
                        _Item_N.wSecondGroupName, _Item_N.wGroupAgentCnt ?? 0,
                        Lang.txtMDChartTeamIndividualRatio, _ratio,
                        Lang.txtMDChartTeamAgent, _sumOfAgent);
                    _barDataList.Add(GetNewChartXYBar(_Item_N.wGroupAgentCnt ?? 0, _barDesc, wrapstring(_Item_N.wFirstGroupName), _Item_N.wSecondGroupCode, _Item_N.wGroupType + _Item_N.wFirstGroupCode + "_" + _Item_N.wSecondGroupCode, _Item_N.wGroupAgentList));

                }
            } else if (pDataList is List<GetMD_AgentDataAnalysis_V2_Manage_DinnerResult>) {

                var _tempList = pDataList as List<GetMD_AgentDataAnalysis_V2_Manage_DinnerResult>;
                string _barDesc = string.Empty;
                int? _totalAgent = _tempList.Sum(x => x.wGroupAgentCnt);
                int? _sumOfAgent = 0;
                decimal _ratio = 0;


                //因為介面要每行唔同色..所以先加所有TYPE..
                foreach (var ColorGrp in _tempList.Where(q => q.wSecondGroupCode == "Y").GroupBy(g => g.wFirstGroupCode)) {
                    _barDataList.Add(GetNewChartXYBar(0, "", "", ColorGrp.FirstOrDefault().wFirstGroupCode + ColorGrp.FirstOrDefault().wSecondGroupCode, ""));
                }
                if (wColorCnt > 0 && _barDataList.Count < wColorCnt - 1) { //補充空缺
                    for (int i = _barDataList.Count; i < wColorCnt - 1; i++)
                        _barDataList.Add(new ChartXYBarModel() { wGroupTypeCode = "DUMMY_" + i });
                }
                _barDataList.Add(GetNewChartXYBar(0, "", "", _tempList.Where(q => q.wSecondGroupCode == "N").Select(s => s.wSecondGroupCode).FirstOrDefault(), ""));


                foreach (var firstGroup in _tempList.GroupBy(g => g.wFirstGroupCode)) { //Group by wFirstGroupCode (即棒形圖X軸上的每一條Bar為1 group)
                                                                                        // Group by wSecondGroupCode (多截棍的每一截為1 group, -->這裡是 有飯局, 沒有飯局)


                    GetMD_AgentDataAnalysis_V2_Manage_DinnerResult _Item_Y = firstGroup.Where(q => q.wSecondGroupCode == "Y").FirstOrDefault();
                    GetMD_AgentDataAnalysis_V2_Manage_DinnerResult _Item_N = firstGroup.Where(q => q.wSecondGroupCode == "N").FirstOrDefault();


                    _sumOfAgent = firstGroup.Sum(x => x.wGroupAgentCnt) ?? 0;


                    _ratio = _sumOfAgent == 0 ? 0 : (decimal)_Item_Y.wGroupAgentCnt / (decimal)_sumOfAgent;
                    _barDesc = string.Format("{0}: {1}\n{2}: {3:P0}\n{4}: {5}",
                        _Item_Y.wFirstGroupName, _Item_Y.wGroupAgentCnt ?? 0,
                        Lang.txtMDChartTeamIndividualRatio, _ratio,
                        Lang.txtMDChartTeamAgent, _sumOfAgent);
                    _barDataList.Add(GetNewChartXYBar(_Item_Y.wGroupAgentCnt ?? 0, _barDesc, wrapstring(_Item_Y.wFirstGroupName), _Item_Y.wFirstGroupCode + _Item_Y.wSecondGroupCode, _Item_Y.wGroupType + _Item_Y.wFirstGroupCode + "_" + _Item_Y.wSecondGroupCode, _Item_Y.wGroupAgentList));


                    _ratio = _sumOfAgent == 0 ? 0 : (decimal)_Item_N.wGroupAgentCnt / (decimal)_sumOfAgent;
                    _barDesc = string.Format("{0}: {1}\n{2}: {3:P0}\n{4}: {5}",
                        _Item_N.wFirstGroupName, _Item_N.wGroupAgentCnt ?? 0,
                        Lang.txtMDChartTeamIndividualRatio, _ratio,
                        Lang.txtMDChartTeamAgent, _sumOfAgent);
                    _barDataList.Add(GetNewChartXYBar(_Item_N.wGroupAgentCnt ?? 0, _barDesc, wrapstring(_Item_N.wFirstGroupName), _Item_N.wSecondGroupCode, _Item_N.wGroupType + _Item_N.wFirstGroupCode + "_" + _Item_N.wSecondGroupCode, _Item_N.wGroupAgentList));

                }
            } else if (pDataList is List<GetMD_AgentLocationDataAnalysisResult>) {
                List<GetMD_AgentLocationDataAnalysisResult> _tmpDataList = pDataList as List<GetMD_AgentLocationDataAnalysisResult>;
                int _totalAgentCnt = (int)_tmpDataList.Sum(s => s.wGroupAgentCnt + s.wGroupOtherCnt);

                foreach (GetMD_AgentLocationDataAnalysisResult _item in _tmpDataList) {
                    string _barDesc = string.Empty;
                    int _sumOfAgent = 0;
                    decimal _ratio;
                    decimal _allRatio;

                    _sumOfAgent = (int)(_item.wGroupAgentCnt + _item.wGroupOtherCnt);
                    _allRatio = _totalAgentCnt == 0 ? 0 : (decimal)_sumOfAgent / _totalAgentCnt;

                    //Count
                    _ratio = _sumOfAgent == 0 ? 0 : (decimal)_item.wGroupAgentCnt / _sumOfAgent;
                    _barDesc = string.Format("{0}: {1}\n{2}: {3:P0}\n{4}: {5}\n{6}: {7:P0}",
                        _item.wGroupName, _item.wGroupAgentCnt ?? 0,
                        Lang.txtMDChartTeamIndividualRatio, _ratio,
                        Lang.txtMDChartTeamAgent, _sumOfAgent,
                        Lang.txtMDChartTeamAgentRatio, _allRatio);
                    _barDataList.Add(GetNewChartXYBar(_item.wGroupAgentCnt ?? 0, _barDesc, _item.wGroupName, Lang.txtMDChartTeamCountAgent));

                    //NotCount
                    _ratio = _sumOfAgent == 0 ? 0 : (decimal)_item.wGroupOtherCnt / _sumOfAgent;
                    _barDesc = string.Format("{0}: {1}\n{2}: {3:P0}\n{4}: {5}\n{6}: {7:P0}",
                        _item.wGroupName, _item.wGroupOtherCnt ?? 0,
                        Lang.txtMDChartTeamIndividualRatio, _ratio,
                        Lang.txtMDChartTeamAgent, _sumOfAgent,
                        Lang.txtMDChartTeamAgentRatio, _allRatio);
                    _barDataList.Add(GetNewChartXYBar(_item.wGroupOtherCnt ?? 0, _barDesc, _item.wGroupName, Lang.txtMDChartTeamNotCountAgent));
                };
            } else if (pDataList is List<GetMD_AgentLocationDataAnalysisDtlResult>) {
                List<GetMD_AgentLocationDataAnalysisDtlResult> _tmpDataList = pDataList as List<GetMD_AgentLocationDataAnalysisDtlResult>;
                int _totalAgentCnt = (int)_tmpDataList.Sum(s => s.wGroupAgentCnt + s.wGroupOtherCnt);

                foreach (GetMD_AgentLocationDataAnalysisDtlResult _item in _tmpDataList) {
                    string _barDesc = string.Empty;
                    int _sumOfAgent = 0;
                    decimal _ratio;
                    decimal _allRatio;
                    string _argumentDesc = _item.wFirstGroupName + " - " + _item.wSecondGroupName;

                    _sumOfAgent = (int)_tmpDataList.Where(s => s.wFirstGroupCode == _item.wFirstGroupCode && s.wSecondGroupCode == _item.wSecondGroupCode).Sum(s => s.wGroupAgentCnt);
                    _allRatio = _totalAgentCnt == 0 ? 0 : (decimal)_sumOfAgent / _totalAgentCnt;

                    _ratio = _sumOfAgent == 0 ? 0 : (decimal)_item.wGroupAgentCnt / _sumOfAgent;
                    _barDesc = string.Format("{0}: {1}\n{2}: {3:P0}\n{4}: {5}\n{6}: {7:P0}",
                        _argumentDesc, _item.wGroupAgentCnt ?? 0,
                        Lang.txtMDChartTeamIndividualRatio, _ratio,
                        Lang.txtMDChartTeamAgent, _sumOfAgent,
                        Lang.txtMDChartTeamAgentRatio, _allRatio);
                    _barDataList.Add(GetNewChartXYBar(_item.wGroupAgentCnt ?? 0, _barDesc, _argumentDesc, _item.wThirdGroupName));
                }
            } else if (pDataList is List<GetMD_AgentSpecialIdentityDataAnalysisResult>) {
                List<GetMD_AgentSpecialIdentityDataAnalysisResult> _tmpDataList = pDataList as List<GetMD_AgentSpecialIdentityDataAnalysisResult>;
                int _totalAgentCnt = (int)_tmpDataList.Sum(s => s.wActive_Cnt + s.wInactive_Cnt + s.wBlacklist_Cnt);

                foreach (GetMD_AgentSpecialIdentityDataAnalysisResult _item in _tmpDataList) {
                    string _barDesc = string.Empty;
                    int _sumOfAgent = 0;
                    decimal _ratio;
                    decimal _allRatio;

                    _sumOfAgent = (int)(_item.wActive_Cnt + _item.wInactive_Cnt + _item.wBlacklist_Cnt);
                    _allRatio = _totalAgentCnt == 0 ? 0 : (decimal)_sumOfAgent / _totalAgentCnt;

                    //Active
                    _ratio = _sumOfAgent == 0 ? 0 : (decimal)_item.wActive_Cnt / _sumOfAgent;
                    _barDesc = string.Format("{0}: {1}\n{2}: {3:P0}\n{4}: {5}\n{6}: {7:P0}",
                        Lang.typeStatus_A, _item.wActive_Cnt ?? 0,
                        Lang.txtMDChartTeamIndividualRatio, _ratio,
                        Lang.txtMDChartTeamAgent, _sumOfAgent,
                        Lang.txtMDChartTeamAgentRatio, _allRatio);
                    _barDataList.Add(GetNewChartXYBar(_item.wActive_Cnt ?? 0, _barDesc, _item.wLabelTitle, Lang.typeStatus_A));

                    //Inactive
                    _ratio = _sumOfAgent == 0 ? 0 : (decimal)_item.wInactive_Cnt / _sumOfAgent;
                    _barDesc = string.Format("{0}: {1}\n{2}: {3:P0}\n{4}: {5}\n{6}: {7:P0}",
                        Lang.typeStatus_I, _item.wInactive_Cnt ?? 0,
                        Lang.txtMDChartTeamIndividualRatio, _ratio,
                        Lang.txtMDChartTeamAgent, _sumOfAgent,
                        Lang.txtMDChartTeamAgentRatio, _allRatio);
                    _barDataList.Add(GetNewChartXYBar(_item.wInactive_Cnt ?? 0, _barDesc, _item.wLabelTitle, Lang.typeStatus_I));

                    //Bad Debt (Blacklist)
                    _ratio = _sumOfAgent == 0 ? 0 : (decimal)_item.wBlacklist_Cnt / _sumOfAgent;
                    _barDesc = string.Format("{0}: {1}\n{2}: {3:P0}\n{4}: {5}\n{6}: {7:P0}",
                        Lang.txtBadDebt, _item.wBlacklist_Cnt ?? 0,
                        Lang.txtMDChartTeamIndividualRatio, _ratio,
                        Lang.txtMDChartTeamAgent, _sumOfAgent,
                        Lang.txtMDChartTeamAgentRatio, _allRatio);
                    _barDataList.Add(GetNewChartXYBar(_item.wBlacklist_Cnt ?? 0, _barDesc, _item.wLabelTitle, Lang.txtBadDebt));
                };
            } else if (pDataList is List<GetMD_AgentDataAnalysis_V2_MarkerCommResult>) {
                List<GetMD_AgentDataAnalysis_V2_MarkerCommResult> _tmpDataList = pDataList as List<GetMD_AgentDataAnalysis_V2_MarkerCommResult>;
                string _barDesc = string.Empty;
                int? _totalAgent = _tmpDataList.Sum(x => x.wGroupAgentCnt);
                int? _sumOfAgent = 0;
                decimal _ratio = 0;
                List<GetMD_AgentDataAnalysis_V2_MarkerCommResult> displayList = _tmpDataList;

                //因為介面要每行唔同色..所以先加所有TYPE..

                foreach (var ColorGrp in _tmpDataList.GroupBy(g => g.wFirstGroupCode)) {
                    _barDataList.Add(GetNewChartXYBar(0, "", "", ColorGrp.FirstOrDefault().wFirstGroupCode + ColorGrp.FirstOrDefault().wSecondGroupCode, ""));
                }
                if (wColorCnt > 0 && _barDataList.Count < wColorCnt - 1) {//補充空缺
                    for (int i = _barDataList.Count; i < wColorCnt - 1; i++)
                        _barDataList.Add(new ChartXYBarModel() { wGroupTypeCode = "DUMMY_" + i });
                }
                _barDataList.Add(GetNewChartXYBar(0, "", "", _tmpDataList.Where(q => q.wSecondGroupCode == "N").Select(s => s.wSecondGroupCode).FirstOrDefault(), ""));


                int tenthousand = 10000;

                //Handle Year
                if (pGroupType == MDChartGroupType.ReturnMCommSet_Year) {


                    //已還款當月
                    List<ChartXYBarModel> barData_ThisMonthPaid = displayList.GroupBy(a => a.wFirstGroupCode).Select(g => new ChartXYBarModel {
                        wBarValue = Convert.ToInt32((g.Sum(x=>x.wGroupThirdAmtHKD)) / tenthousand),
                        wBarDesc = string.Format(
                            "{0}: {1}" + Lang.global_txt10k + " ({2}: {3}" + Lang.global_txt10k + ")" +  //非當月已回M佣金: xx萬 (已回M數: xx萬)
                            Environment.NewLine +
                            "{4}: {5}" + Lang.global_txt10k + " ({6}: {7}" + Lang.global_txt10k + ")" +  //當月出M已回M佣金: xx萬 (已回M數: xx萬)
                            Environment.NewLine +
                            "{8}: {9}" + Lang.global_txt10k + " ({10}: {11}" + Lang.global_txt10k + ")" + //未收佣金: XX 萬 (未回M數: xx萬 )
                             Environment.NewLine +
                            "{12}: {13}" + Lang.global_txt10k + " ({14}: {15}" + Lang.global_txt10k + ")" + //已收佣金: XX 萬 (已回M數: xx萬)
                             Environment.NewLine +
                             "{16}: {17}" + Lang.global_txt10k + //當月總可得佣金: 10,7萬
                             Environment.NewLine +
                              "{18}: {19}" + Lang.global_txt10k, //當月總M數: 10,716.38萬

                        Lang.txtNonCurYearReturnMCommission, (g.Sum(x => x.wReturnNonCurMthComm) / tenthousand).GetValueOrDefault().ToString("0.##"), Lang.txtReturnM, (g.Sum(x => x.wReturnNonCurMthAmt) / tenthousand).GetValueOrDefault().ToString("0.##"), // 非當月已回M佣金
                        Lang.txtCurYearReturnMCommission, (g.Sum(x => x.wReturnCurMthComm) / tenthousand).GetValueOrDefault().ToString("0.##"), Lang.txtReturnM, (g.Sum(x => x.wReturnCurMthAmt) / tenthousand).GetValueOrDefault().ToString("0.##"), // 當月出M已回M佣金
                        Lang.txtNotReturnMCommission, ((g.Sum(x => x.wGroupAmtHKD) - g.Sum(x => x.wGroupOtherAmtHKD)) / tenthousand).GetValueOrDefault().ToString("0.##") , Lang.txtNotReturnM , ((g.Sum(x => x.wTotIOUAmt) - g.Sum(x => x.wTotRTNAmt)) / tenthousand).GetValueOrDefault().ToString("0.##"),  //未收佣金
                        Lang.txtReturnMCommission, (g.Sum(x => x.wGroupOtherAmtHKD) / tenthousand).GetValueOrDefault().ToString("0.##") , Lang.txtReturnM , ((g.Sum(x => x.wTotRTNAmt)) / tenthousand).GetValueOrDefault().ToString("0.##"),  //已收佣金
                        Lang.txtCurYearTotalCommission, (g.Sum(x => x.wGroupAmtHKD) / tenthousand).GetValueOrDefault().ToString("0.##"), //當月總可得佣金
                        Lang.txtCurYearTotalReturnM, (g.Sum(x => x.wTotIOUAmt) / tenthousand).GetValueOrDefault().ToString("0.##") //當月總M數
                        ),
                        wArgumentDesc = g.First().wFirstGroupName,
                        // wArgumentDesc = "",
                        wGroupTypeCode = "MDChartReturnMCommSet_Year_0" + g.First().wFirstGroupCode,
                        wGroupTypeCode2 = "MDChartReturnMCommSet_Year_0" + g.First().wFirstGroupCode,
                        wGroupAgentList = string.Join(",", (g.Select(s => s.wGroupAgentList).Aggregate((current, next) => current + "," + next) ?? string.Empty).Split(',').Distinct()).Trim(',')
                    }
                    ).ToList();


                    //已還錢
                    List<ChartXYBarModel> barData_Paid = displayList.GroupBy(a => a.wFirstGroupCode).Select(g => new ChartXYBarModel {
                        wBarValue = Convert.ToInt32((g.Sum(x => x.wGroupOtherAmtHKD) - g.Sum(x => x.wGroupThirdAmtHKD)) / tenthousand),
                        wBarDesc = string.Format(
                            "{0}: {1}" + Lang.global_txt10k + " ({2}: {3}" + Lang.global_txt10k + ")" +  //非當月已回M佣金: xx萬 (已回M數: xx萬)
                            Environment.NewLine +
                            "{4}: {5}" + Lang.global_txt10k + " ({6}: {7}" + Lang.global_txt10k + ")" +  //當月出M已回M佣金: xx萬 (已回M數: xx萬)
                            Environment.NewLine +
                            "{8}: {9}" + Lang.global_txt10k  + " ({10}: {11}" + Lang.global_txt10k + ")" + //未收佣金: XX 萬 (未回M數: xx萬 )
                             Environment.NewLine +
                            "{12}: {13}" + Lang.global_txt10k + " ({14}: {15}" + Lang.global_txt10k + ")" + //已收佣金: XX 萬 (已回M數: xx萬)
                             Environment.NewLine +
                             "{16}: {17}" + Lang.global_txt10k + //當月總可得佣金: 10,7萬
                             Environment.NewLine +
                              "{18}: {19}" + Lang.global_txt10k, //當月總M數: 10,716.38萬

                     Lang.txtNonCurYearReturnMCommission, (g.Sum(x => x.wReturnNonCurMthComm) / tenthousand).GetValueOrDefault().ToString("0.##"), Lang.txtReturnM, (g.Sum(x => x.wReturnNonCurMthAmt) / tenthousand).GetValueOrDefault().ToString("0.##"), // 非當月已回M佣金
                        Lang.txtCurYearReturnMCommission, (g.Sum(x => x.wReturnCurMthComm) / tenthousand).GetValueOrDefault().ToString("0.##"), Lang.txtReturnM, (g.Sum(x => x.wReturnCurMthAmt) / tenthousand).GetValueOrDefault().ToString("0.##"), // 當月出M已回M佣金
                        Lang.txtNotReturnMCommission, ((g.Sum(x => x.wGroupAmtHKD) - g.Sum(x => x.wGroupOtherAmtHKD)) / tenthousand).GetValueOrDefault().ToString("0.##"), Lang.txtNotReturnM, ((g.Sum(x => x.wTotIOUAmt) - g.Sum(x => x.wTotRTNAmt)) / tenthousand).GetValueOrDefault().ToString("0.##"),  //未收佣金
                        Lang.txtReturnMCommission, (g.Sum(x => x.wGroupOtherAmtHKD) / tenthousand).GetValueOrDefault().ToString("0.##"), Lang.txtReturnM, ((g.Sum(x => x.wTotRTNAmt)) / tenthousand).GetValueOrDefault().ToString("0.##"),  //已收佣金
                        Lang.txtCurYearTotalCommission, (g.Sum(x => x.wGroupAmtHKD) / tenthousand).GetValueOrDefault().ToString("0.##"), //當月總可得佣金
                        Lang.txtCurYearTotalReturnM, (g.Sum(x => x.wTotIOUAmt) / tenthousand).GetValueOrDefault().ToString("0.##") //當月總M數
                        ),
                        wArgumentDesc = g.First().wFirstGroupName,
                        // wArgumentDesc = "",
                        wGroupTypeCode = "MDChartReturnMCommSet_Year_1" + g.First().wFirstGroupCode,
                        wGroupTypeCode2 = "MDChartReturnMCommSet_Year_1" + g.First().wFirstGroupCode,
                        wGroupAgentList = string.Join(",", (g.Select(s => s.wGroupAgentList).Aggregate((current, next) => current + "," + next) ?? string.Empty).Split(',').Distinct()).Trim(',')
                        }
                    ).ToList();

                    //總回M佣金
                    List<ChartXYBarModel> barData_Total = displayList.GroupBy(a => a.wFirstGroupCode).Select(g => new ChartXYBarModel {
                       wBarValue = Convert.ToInt32((g.Sum(x => x.wGroupAmtHKD) - g.Sum(x => x.wGroupOtherAmtHKD) - g.Sum(x => x.wGroupThirdAmtHKD)) / tenthousand),
                       // wBarValue = Convert.ToInt32((g.Sum(x => x.wGroupAmtHKD)) / tenthousand),
                        wBarDesc = string.Format(
                            "{0}: {1}" + Lang.global_txt10k + " ({2}: {3}" + Lang.global_txt10k + ")" +  //非當月已回M佣金: xx萬 (已回M數: xx萬)
                            Environment.NewLine +
                            "{4}: {5}" + Lang.global_txt10k + " ({6}: {7}" + Lang.global_txt10k + ")" +  //當月出M已回M佣金: xx萬 (已回M數: xx萬)
                            Environment.NewLine +
                            "{8}: {9}" + Lang.global_txt10k + " ({10}: {11}" + Lang.global_txt10k + ")" + //未收佣金: XX 萬 (未回M數: xx萬 )
                             Environment.NewLine +
                            "{12}: {13}" + Lang.global_txt10k + " ({14}: {15}" + Lang.global_txt10k + ")" + //已收佣金: XX 萬 (已回M數: xx萬)
                             Environment.NewLine +
                             "{16}: {17}" + Lang.global_txt10k + //當月總可得佣金: 10,7萬
                             Environment.NewLine +
                              "{18}: {19}" + Lang.global_txt10k, //當月總M數: 10,716.38萬

                        Lang.txtNonCurYearReturnMCommission, (g.Sum(x => x.wReturnNonCurMthComm) / tenthousand).GetValueOrDefault().ToString("0.##"), Lang.txtReturnM, (g.Sum(x => x.wReturnNonCurMthAmt) / tenthousand).GetValueOrDefault().ToString("0.##"), // 非當月已回M佣金
                        Lang.txtCurYearReturnMCommission, (g.Sum(x => x.wReturnCurMthComm) / tenthousand).GetValueOrDefault().ToString("0.##"), Lang.txtReturnM, (g.Sum(x => x.wReturnCurMthAmt) / tenthousand).GetValueOrDefault().ToString("0.##"), // 當月出M已回M佣金
                        Lang.txtNotReturnMCommission, ((g.Sum(x => x.wGroupAmtHKD) - g.Sum(x => x.wGroupOtherAmtHKD)) / tenthousand).GetValueOrDefault().ToString("0.##"), Lang.txtNotReturnM, ((g.Sum(x => x.wTotIOUAmt) - g.Sum(x => x.wTotRTNAmt)) / tenthousand).GetValueOrDefault().ToString("0.##"),  //未收佣金
                        Lang.txtReturnMCommission, (g.Sum(x => x.wGroupOtherAmtHKD) / tenthousand).GetValueOrDefault().ToString("0.##"), Lang.txtReturnM, ((g.Sum(x => x.wTotRTNAmt)) / tenthousand).GetValueOrDefault().ToString("0.##"),  //已收佣金
                        Lang.txtCurYearTotalCommission, (g.Sum(x => x.wGroupAmtHKD) / tenthousand).GetValueOrDefault().ToString("0.##"), //當月總可得佣金
                        Lang.txtCurYearTotalReturnM, (g.Sum(x => x.wTotIOUAmt) / tenthousand).GetValueOrDefault().ToString("0.##") //當月總M數
                        ),
                        wArgumentDesc = g.First().wFirstGroupName,
                        // wArgumentDesc = "",
                        wGroupTypeCode = "MDChartReturnMCommSet_Year_2" + g.First().wFirstGroupCode,
                        wGroupTypeCode2 = "MDChartReturnMCommSet_Year_2" + g.First().wFirstGroupCode,
                        wGroupAgentList = string.Join(",", (g.Select(s => s.wGroupAgentList).Aggregate((current, next) => current + "," + next) ?? string.Empty).Split(',').Distinct()).Trim(',')
                    }
                    ).ToList();

                    for (int i = 0; i < barData_Paid.Count; i++) {
                        ChartXYBarModel data = barData_ThisMonthPaid[i];
                        _barDataList.Add(GetNewChartXYBar(data.wBarValue, data.wBarDesc, data.wArgumentDesc, data.wGroupTypeCode, data.wGroupTypeCode2, data.wGroupAgentList));
                        data = barData_Paid[i];
                        _barDataList.Add(GetNewChartXYBar(data.wBarValue, data.wBarDesc, data.wArgumentDesc, data.wGroupTypeCode, data.wGroupTypeCode2, data.wGroupAgentList));
                        data = barData_Total[i];
                        _barDataList.Add(GetNewChartXYBar(data.wBarValue, data.wBarDesc, data.wArgumentDesc, data.wGroupTypeCode, data.wGroupTypeCode2, data.wGroupAgentList));


                    }


                }
                //Handle Month
                //if (pGroupType == MDChartGroupType.ReturnMCommSet_Month) {

                //}
            } else if (pDataList is List<GetMD_AgentDataAnalysis_V2_MarkerComm_IOURTNRatioResult>) {
                List<GetMD_AgentDataAnalysis_V2_MarkerComm_IOURTNRatioResult> _tmpDataList = pDataList as List<GetMD_AgentDataAnalysis_V2_MarkerComm_IOURTNRatioResult>;
                string _barDesc = string.Empty;
                decimal _ratio = 0;
                List<GetMD_AgentDataAnalysis_V2_MarkerComm_IOURTNRatioResult> displayList = _tmpDataList;

                int tenthousand = 10000;

                foreach (GetMD_AgentDataAnalysis_V2_MarkerComm_IOURTNRatioResult _item in _tmpDataList) {
                    _ratio = _item.wGroupAmtHKD == 0 ? 0 : (_item.wGroupOtherAmtHKD.Value / _item.wGroupAmtHKD.Value) * 100;

                    _barDesc = string.Format("{0}: {1}{2}\n{3}: {4}{5}\n{6}: {7}",
                        Lang.txtThisMonthReturnMCommission,
                        (_item.wGroupOtherAmtHKD.Value / tenthousand).ToString(ConstantString.STR_AMT_FORMAT_TWO),
                         Lang.global_txt10k,
                         Lang.txtThisMonthTotalReturnMCommission,
                        (_item.wGroupAmtHKD.Value / tenthousand).ToString(ConstantString.STR_AMT_FORMAT_TWO),
                        Lang.global_txt10k,
                        Lang.txtThisMonthTotalReturnMCommissionRate,
                        _ratio.ToString(ConstantString.STR_PERCENT_FORMAT_SHORT)
                    );
                    _barDataList.Add(GetNewChartXYBar((int)_ratio, _barDesc, _item.wFirstGroupName + _item.wSecondGroupName, _item.wGroupType, _item.wGroupType + "_" + _item.wFirstGroupCode + _item.wSecondGroupCode, _item.wGroupAgentList));
                };
            }


            return _barDataList;

        }

        public static List<ChartXYRankBarModel> GetChartXYRollingWinDataList(List<GetMD_AgentRollingAndWinLossRankResult> pDataList, MDChartBarType pBarType, char pIsWin = 'Y') {

            try {
                string _tooltipline2 = string.Empty;
                List<ChartXYRankBarModel> _barList = new List<ChartXYRankBarModel>();
                if (pBarType == MDChartBarType.Rolling) {
                    pDataList = pDataList.OrderByDescending(s => s.wRollingRank).ToList();
                    _tooltipline2 = Lang.wRollingRank;
                } else if (pBarType == MDChartBarType.WinLoss && pIsWin == 'Y') {
                    pDataList = pDataList.OrderByDescending(s => s.wWinLossRank).ToList();
                    _tooltipline2 = Lang.wWinLossRank_Win;
                } else if (pBarType == MDChartBarType.WinLoss && pIsWin == 'N') {
                    pDataList = pDataList.OrderByDescending(s => s.wWinLossRank).ToList();
                    _tooltipline2 = Lang.wWinLossRank_Loss;
                }

                pDataList.ForEach(s => {
                    string _label1 = SysInfo.mLookup.Where(q => q.wCode == s.wAgentType && q.wType == "AGENTTYPE").Select(q => q.wTitle).FirstOrDefault();
                    _label1 = !string.IsNullOrEmpty(_label1) ? " (" + _label1 + ")" : "";
                    string _rankDisplay = string.Concat(s.wAgentCode_Old, ' ', s.wCName, _label1).TrimEnd();

                    _barList.Add(new ChartXYRankBarModel() {
                        wBarValue = Convert.ToDecimal(Func.GetValueByBase((pBarType == MDChartBarType.Rolling) ? (s.wTotalRollingHKD ?? 0) : (s.wTotalWinLossHKD ?? 0)).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT)),
                        wRank = (pBarType == MDChartBarType.Rolling) ? s.wRollingRank ?? 0 : s.wWinLossRank ?? 0,
                        wRankDisplay = _rankDisplay,
                        wToolTipLine1 = (string.Format("{0}({1})", Func.GetValueByBase((pBarType == MDChartBarType.Rolling) ? (s.wTotalRollingHKD ?? 0) : (s.wTotalWinLossHKD ?? 0)).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT), Lang.tenk)),
                        wToolTipLine2 = (string.Format("{0} : {1}{2}{3}", _tooltipline2, Lang.global_txtNumber, ((pBarType == MDChartBarType.Rolling) ? s.wRollingRank : s.wWinLossRank), Lang.global_txtPoint)),
                        wShowShare = s.wIsShareHolder == "Y",
                        wShowMarketLevelType = s.wIsStar == "Y"
                    });
                });
                return _barList;
            } catch (System.Exception _ex) {

                throw;
            }

        }

        public static int GetChartRotation(List<ChartPieModel> pDataList, MDChartGroupType pGroupType) {
            int _ChartRotation = 0;
            switch (pGroupType) {
                case MDChartGroupType.CurYearMthPlaceIn:
                case MDChartGroupType.CreditPlaceIn:
                case MDChartGroupType.CashAndMarkerPlaceIn:
                case MDChartGroupType.TripType:
                case MDChartGroupType.PlaceInGift:
                case MDChartGroupType.PlaceInRecord:
                    if (pDataList.Count() == 2) {
                        decimal _firstPercent = pDataList.Select(s => s.wPercent).FirstOrDefault();
                        _ChartRotation = (int)((((decimal)0.5 - _firstPercent) / 2) * 360);
                    }

                    break;
                default:
                    break;
            }
            return _ChartRotation;
        }

        public static List<ChartStepLineModel> GetChartStepLineDataList<T>(List<T> pDataList, MDChartGroupType pGroupType = MDChartGroupType.ForeignTourCnt) {
            List<ChartStepLineModel> _lineList = new List<ChartStepLineModel>();
            List<GetMD_AgentDataAnalysisV2Result> _dataList = new List<GetMD_AgentDataAnalysisV2Result>();

            _dataList = (pDataList as List<GetMD_AgentDataAnalysisV2Result>).Where(p => p.wGroupType == pGroupType.ToString()).OrderBy(p => p.wSeqNo).ToList();

            if (_dataList == null || _dataList.Count == 0)
                return _lineList;

            switch (pGroupType) {
                case MDChartGroupType.DaysTrend:
                    _dataList.ForEach(t => _lineList.Add(new ChartStepLineModel() {
                        wGroupTypeCode = t.wGroupCode,
                        wLineValue = (int)(t.wGroupAgentCnt ?? 0)
                    }));
                    break;
            }

            return _lineList;
        }

        private static ChartXYBarModel GetNewChartXYBar(int pBarValue, string pBarDesc, string pArgumentDesc, string pGroupTypeCode, string pFirstGroupTypeCode = "", string pGroupAgentList = "") {
            return new ChartXYBarModel() {
                wBarValue = pBarValue,
                wBarDesc = pBarDesc,
                wArgumentDesc = pArgumentDesc,
                wGroupTypeCode = pGroupTypeCode,
                wGroupTypeCode2 = pFirstGroupTypeCode,
                wGroupAgentList = pGroupAgentList
            };
        }

        private static List<GetMD_AgentDataAnalysisResult> ConvertV2ModelToGetMD_AgentDataAnalysis<T>(List<T> pDataList) {
            List<GetMD_AgentDataAnalysisResult> _rtnList = new List<GetMD_AgentDataAnalysisResult>();
            return _rtnList;
        }
        private static string wrapstring(string pStr) {
            if (!string.IsNullOrEmpty(pStr)) {
                int _AddCheck = 7;
                for (int i = 0; i < pStr.Length; i++) {
                    if (i == _AddCheck) {
                        pStr = pStr.Insert(_AddCheck, "\n");
                        _AddCheck = _AddCheck + 9;
                    }
                }
            }
            return pStr;
        }
    }
}
