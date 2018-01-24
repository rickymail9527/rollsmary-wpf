using RollsMary.Marketing.Data;
using RollsMary.Marketing.MarketingService;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models.Chart;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text.RegularExpressions;

namespace RollsMary.Marketing.Helpers {
    public class ChartDbUtil {
        public static List<ChartPieModel> GetChartPieDataList<T>(List<T> pDataList, MDChartGroupType pGroupType = MDChartGroupType.ForeignTourCnt, MDChartGroupPercentBy pPercentBy = MDChartGroupPercentBy.GroupAgentCnt, bool pIsNotDataLoadDefaultData = false) {
            bool _isHadData = true;
            decimal _totalValue = 0;
            List<ChartPieModel> _pieList = new List<ChartPieModel>();

            if (pDataList == null || pDataList.Count() == 0) {
                _isHadData = false;
            }

            if (pDataList is List<GetMD_AgentDataAnalysisResult>) {
                List<GetMD_AgentDataAnalysisResult> _dataList = (pDataList as List<GetMD_AgentDataAnalysisResult>).Where(p => p.wGroupType == pGroupType.ToString()).OrderBy(p => p.wSeqNo).ToList();
                if (pGroupType == MDChartGroupType.AccountMainStructure_Summary)
                    _dataList = (pDataList as List<GetMD_AgentDataAnalysisResult>).Where(p => p.wGroupType == MDChartGroupType.AccountMainStructure.ToString()).OrderBy(p => p.wSeqNo).ToList();
                if (_dataList == null || _dataList.Count() == 0 || (_dataList.Where(r => r.wGroupAgentCnt != 0).Count() <= 0 && _dataList.Where(r => r.wGroupAmtHKD != 0).Count() <= 0)) {
                    _isHadData = false;
                }

                if (!_isHadData) {
                    if (pIsNotDataLoadDefaultData) {
                        _dataList = ChartDbDemoRepository.GetMD_AgentDataAnalysis().Where(p => p.wGroupType == pGroupType.ToString()).OrderByDescending(p => p.wOrder).ToList();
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
                            wGroupTypeCode = (t.wGroupCode ?? "").ToUpper()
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
                    case MDChartGroupType.RollingCashAndMarker:
                    case MDChartGroupType.ContactTypeAgentCnt:
                    case MDChartGroupType.AccountMainStructure:
                    case MDChartGroupType.AllAccount:
                        _totalValue = _dataList.Sum(s => s.wGroupAgentCnt ?? 0);
                        _dataList.ForEach(t => _pieList.Add(new ChartPieModel() {
                            wPercent = (_totalValue == 0) ? (1 / (decimal)_dataList.Count()) : ((t.wGroupAgentCnt ?? 0) / _totalValue),
                            wPointName = t.wGroupName,
                            wSubDesc = string.Format("{0:P0},{1}{2}", (_totalValue == 0) ? 0 : (t.wGroupAgentCnt / _totalValue), t.wGroupAgentCnt, Lang.wGroupAgentCnt),
                            wGroupTypeCode = (t.wGroupCode ?? "").ToUpper()

                        }));
                        break;

                    case MDChartGroupType.ContactAgentCnt:
                    case MDChartGroupType.Credit:
                        _totalValue = _dataList.Sum(s => s.wGroupAgentCnt ?? 0);
                        _dataList.ForEach(t => _pieList.Add(new ChartPieModel() {
                            wPercent = (_totalValue == 0) ? 1 : (t.wGroupAgentCnt ?? 0),
                            wPointFirstName = Regex.Split(t.wGroupName, ",").FirstOrDefault(),
                            wPointSecondName = Regex.Split(t.wGroupName, ",").Count() > 1 ? Regex.Split(t.wGroupName, ",").LastOrDefault() : null,
                            wSubDesc = string.Format("{0:P0},{1}{2}", (_totalValue == 0) ? 0 : (t.wGroupAgentCnt / _totalValue), t.wGroupAgentCnt, Lang.wGroupAgentCnt),
                            wGroupTypeCode = (t.wGroupCode ?? "").ToUpper()
                        }));
                        break;
                    case MDChartGroupType.AccountMainStructure_Summary:
                        decimal _activeValue = 0;
                        decimal _blackListValue = 0;
                        decimal _inActiveValue = 0;

                        _totalValue = _dataList.Sum(s => s.wGroupAgentCnt ?? 0);
                        _activeValue = _dataList.Where(s => s.wGroupCode == "Account_Main_Structure_Active" || s.wGroupCode == "Account_Main_Structure_Credit" || s.wGroupCode == "Account_Main_Structure_Boss_Special").Sum(s => s.wGroupAgentCnt ?? 0);
                        _blackListValue = _dataList.Where(s => s.wGroupCode == "Account_Main_Structure_BlackList").Sum(s => s.wGroupAgentCnt ?? 0);
                        _inActiveValue = _dataList.Where(s => s.wGroupCode == "Account_Main_Structure_Inactive" || s.wGroupCode == "Account_Main_Structure_Inactive_NoReturn" || s.wGroupCode == "Account_Main_Structure_Inactive_StopM").Sum(s => s.wGroupAgentCnt ?? 0);


                        _pieList.Add(new ChartPieModel() {
                            wPercent = (_totalValue == 0) ? 1 : _activeValue,
                            wPointName = Lang.typeStatus_A,
                            wSubDesc = string.Format("{0:P0} , {1}{2}", (_totalValue == 0) ? 0 : _activeValue / _totalValue, _activeValue, Lang.wGroupAgentCnt),
                            wGroupTypeCode = "Account_Main_Structure_Summary_Active"
                        });

                        _pieList.Add(new ChartPieModel() {
                            wPercent = (_totalValue == 0) ? 1 : _blackListValue,
                            wPointName = Lang.txtBadDebt,
                            wSubDesc = string.Format("{0:P0} , {1}{2}", (_totalValue == 0) ? 0 : _blackListValue / _totalValue, _blackListValue, Lang.wGroupAgentCnt),
                            wGroupTypeCode = "Account_Main_Structure_Summary_BlackList"
                        });

                        _pieList.Add(new ChartPieModel() {
                            wPercent = (_totalValue == 0) ? 1 : _inActiveValue,
                            wPointName = Lang.typeStatus_I,
                            wSubDesc = string.Format("{0:P0} , {1}{2}", (_totalValue == 0) ? 0 : _inActiveValue / _totalValue, _inActiveValue, Lang.wGroupAgentCnt),
                            wGroupTypeCode = "Account_Main_Structure_Summary_Inactive"
                        });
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
                            wSubDesc = string.Format("{0:P0} , {1}{2}", (_totalValue == 0) ? 0 : (t.wGroupAgentCnt / _totalValue), t.wGroupAgentCnt, Lang.wGroupAgentCnt),
                            wLastDesc = string.Format("{0}({1})", Func.GetValueByBase(t.wGroupAmtHKD).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT), Lang.global_txtTenk),
                            wGroupTypeCode = (t.wGroupCode ?? "").ToUpper()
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

        public static List<ChartXYBarModel> GetXYBarDataList<T>(List<T> pDataList, MDChartGroupType pGroupType = MDChartGroupType.ForeignTourCnt, bool pIsBar2 = false) {
            List<ChartXYBarModel> _barDataList = new List<ChartXYBarModel>();

            if (pDataList == null || pDataList.Count() == 0) {
                return _barDataList;
            }

            if (pDataList is List<GetMD_AgentDataAnalysisResult>) {

                List<GetMD_AgentDataAnalysisResult> _dataList = (pDataList as List<GetMD_AgentDataAnalysisResult>).Where(p => p.wGroupType == pGroupType.ToString()).OrderByDescending(p => p.wSeqNo).ToList();
                if (_dataList == null || _dataList.Count() == 0) {
                    return _barDataList;
                }

                switch (pGroupType) {
                    case MDChartGroupType.ForeignTourCnt:
                        _dataList.ForEach(s => _barDataList.Add(new ChartXYBarModel() {
                            wBarValue = s.wGroupOtherCnt ?? 0, //e.g.5團
                            wBarDesc = string.Format("{0}{1} ，{2}{3}", s.wGroupOtherCnt, Lang.wGroupOtherCnt, s.wGroupAgentCnt, Lang.wGroupAgentCnt),  //e.g.5團 ，2戶
                            wArgumentDesc = string.Format("{0}", s.wGroupName), //1月
                            wGroupTypeCode = (s.wGroupCode ?? "").ToUpper()
                        }));
                        break;
                    case MDChartGroupType.DemandAndComplaint:
                        if (!pIsBar2) {
                            _dataList.ForEach(s => _barDataList.Add(new ChartXYBarModel() {
                                wBarValue = s.wGroupOtherCnt ?? 0, //e.g.5團
                                wBarDesc = string.Format("{0}團 ，{1}戶", s.wGroupOtherCnt, s.wGroupAgentCnt),  //e.g.5團 ，2戶
                                wArgumentDesc = string.Format("{0}月", s.wGroupName) //1月
                            }));
                        } else {
                            //bar2
                            _dataList.ForEach(s => _barDataList.Add(new ChartXYBarModel() {
                                wBarValue = s.wGroupAgentCnt ?? 0, //e.g.5團
                                wBarDesc = string.Format("{0}團 ，{1}戶", s.wGroupOtherCnt, s.wGroupAgentCnt),  //e.g.5團 ，2戶
                                wArgumentDesc = string.Format("{0}月", s.wGroupName) //1月
                            }));
                        }

                        break;
                    case MDChartGroupType.ContactTypeCnt:
                        if (!pIsBar2) {
                            _dataList.ForEach(s => _barDataList.Add(new ChartXYBarModel() {
                                wBarValue = s.wGroupOtherCnt ?? 0, //e.g.5案
                                wBarDesc = string.Format("{0}{1} ，{2}{3}", s.wGroupAgentCnt, Lang.txtMDChartGroupOtherCnt_NotYet, s.wGroupOtherCnt, Lang.txtMDChartGroupOtherCnt_Solution),  //e.g.5未 ，2案
                                wArgumentDesc = string.Format("{0}", s.wGroupName), //1月
                                wGroupTypeCode = (s.wGroupCode ?? "").ToUpper()
                            }));
                        } else {
                            //bar2
                            _dataList.ForEach(s => _barDataList.Add(new ChartXYBarModel() {
                                wBarValue = s.wGroupAgentCnt ?? 0, //e.g.5案
                                wBarDesc = string.Format("{0}{1} ，{2}{3}", s.wGroupAgentCnt, Lang.txtMDChartGroupOtherCnt_NotYet, s.wGroupOtherCnt, Lang.txtMDChartGroupOtherCnt_Solution),  //e.g.5未 ，2案
                                wArgumentDesc = string.Format("{0}", s.wGroupName), //1月
                                wGroupTypeCode = (s.wGroupCode ?? "").ToUpper()
                            }));
                        }
                        break;
                    case MDChartGroupType.AgentComplaintCnt:
                        if (!pIsBar2) {
                            _dataList.ForEach(s => _barDataList.Add(new ChartXYBarModel() {
                                wBarValue = s.wGroupOtherCnt ?? 0, //e.g.5需
                                wBarDesc = string.Format("{0}{1} ，{2}{3}", s.wGroupAgentCnt, Lang.txtMDChartGroupOtherCnt_Complain, s.wGroupOtherCnt, Lang.txtMDChartGroupOtherCnt_Request),  //e.g.5投 ，2需
                                wArgumentDesc = string.Format("{0}", s.wGroupName), //1月
                                wGroupTypeCode = (s.wGroupCode ?? "").ToUpper()
                            }));
                        } else {
                            //bar2
                            _dataList.ForEach(s => _barDataList.Add(new ChartXYBarModel() {
                                wBarValue = s.wGroupAgentCnt ?? 0, //e.g.5需
                                wBarDesc = string.Format("{0}{1} ，{2}{3}", s.wGroupAgentCnt, Lang.txtMDChartGroupOtherCnt_Complain, s.wGroupOtherCnt, Lang.txtMDChartGroupOtherCnt_Request),  //e.g.5投 ，2需
                                wArgumentDesc = string.Format("{0}", s.wGroupName), //1月
                                wGroupTypeCode = (s.wGroupCode ?? "").ToUpper()
                            }));
                        }
                        break;
                    case MDChartGroupType.NewCreditAgentCnt:
                        if (!pIsBar2) {
                            _dataList.ForEach(s => _barDataList.Add(new ChartXYBarModel() {
                                wBarValue = s.wGroupOtherCnt ?? 0 - s.wGroupAgentCnt ?? 0, //e.g.5戶
                                wBarDesc = s.wGroupAgentCnt <= 0 ? string.Format("{0}{1}", s.wGroupOtherCnt, Lang.txtMDChartGroupOtherCnt_AgentCnt) : string.Format("{0}{1} ，{2}{3}", s.wGroupAgentCnt, Lang.txtMDChartGroupOtherCnt_New, s.wGroupOtherCnt, Lang.txtMDChartGroupOtherCnt_AgentCnt),  //e.g.5新 ，2戶
                                wArgumentDesc = string.Format("{0}", s.wGroupName), //1月
                                wGroupTypeCode = (s.wGroupCode ?? "").ToUpper()
                            }));
                        } else {
                            //bar2
                            _dataList.ForEach(s => _barDataList.Add(new ChartXYBarModel() {
                                wBarValue = s.wGroupAgentCnt ?? 0, //e.g.5戶
                                wBarDesc = s.wGroupAgentCnt <= 0 ? string.Format("{0}{1}", s.wGroupOtherCnt, Lang.txtMDChartGroupOtherCnt_AgentCnt) : string.Format("{0}{1} ，{2}{3}", s.wGroupAgentCnt, Lang.txtMDChartGroupOtherCnt_New, s.wGroupOtherCnt, Lang.txtMDChartGroupOtherCnt_AgentCnt),  //e.g.5新 ，2戶
                                wArgumentDesc = string.Format("{0}", s.wGroupName), //1月
                                wGroupTypeCode = (s.wGroupCode ?? "").ToUpper()
                            }));
                        }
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

        private static ChartXYBarModel GetNewChartXYBar(int pBarValue, string pBarDesc, string pArgumentDesc, string pGroupTypeCode) {
            return new ChartXYBarModel() {
                wBarValue = pBarValue,
                wBarDesc = pBarDesc,
                wArgumentDesc = pArgumentDesc,
                wGroupTypeCode = pGroupTypeCode
            };
        }
    }
}
