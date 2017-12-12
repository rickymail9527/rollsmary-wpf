using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls.Chart;
using RollsMary.Marketing.Helpers;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst.Marketing;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Marketing.ViewModel {

    public class TeamAnalysisViewModel : ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            if (_UcChartXYBarTeamVM != null) {
                _UcChartXYBarTeamVM.Cleanup();
            }
            if (UcChartPieLocationVM != null) {
                UcChartPieLocationVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TeamAnalysisViewModel>(TypeKey);
        }

        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    //日期
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Date,
                        pVisibility = true,
                        pSeq = 2,
                        pDateIsShowYearMth = true,
                        pDate_YearMthText = Lang.wVouYearMth,
                        pParentPanel = ParentPanel.NormalPanel,
                    });

                    _spvm.UcDateVM.wYearMth = LoginInfo.wYearMth;
                }
                return _spvm;
            }
        }

        private List<GetMD_AgentLocationDataAnalysisDtlResult> __MD_AgentLocationDataAnalysisDtlList;
        public List<GetMD_AgentLocationDataAnalysisDtlResult> MD_AgentLocationDataAnalysisDtlList {
            get { return __MD_AgentLocationDataAnalysisDtlList; }
            set { Set(() => MD_AgentLocationDataAnalysisDtlList, ref __MD_AgentLocationDataAnalysisDtlList, value); }
        }

        private UcChartXYStackedVerticalViewModel _UcChartXYBarTeamVM;
        public UcChartXYStackedVerticalViewModel UcChartXYBarTeamVM {
            get {
                if (_UcChartXYBarTeamVM == null) {
                    _UcChartXYBarTeamVM = new UcChartXYStackedVerticalViewModel() {
                        ChartTitle = Lang.txtMDChartTeam,
                        ColorOptList = MDChartTeamAnalysisColorOptLst.OptionsTeamColor,
                        AxisXTitle = null,
                        TotalMargin = new System.Windows.Thickness(0, 48, 0, 0)
                    };
                }
                return _UcChartXYBarTeamVM;
            }
        }

        private UcChartPieViewModel _UcChartPieLocationVM;
        public UcChartPieViewModel UcChartPieLocationVM {
            get {
                if (_UcChartPieLocationVM == null) {
                    _UcChartPieLocationVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtLocation,
                        ColorOptList = MDChartTeamAnalysisColorOptLst.OptionsLocationColor,
                        ChartWidth = 430,
                        ChartHeight = 430,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };
                }
                return _UcChartPieLocationVM;
            }
        }

        private UcChartSidebySideStackedBarViewModel _UcChartSidebySideStackedBarVM;
        public UcChartSidebySideStackedBarViewModel UcChartSidebySideStackedBarVM {
            get {
                if (_UcChartSidebySideStackedBarVM == null) {
                    _UcChartSidebySideStackedBarVM = new UcChartSidebySideStackedBarViewModel() {
                        ChartTitle = Lang.txtLocation,
                        ColorOptList = MDChartTeamAnalysisColorOptLst.OptionsLocationColor
                    };
                }
                return _UcChartSidebySideStackedBarVM;
            }
        }

        //private IBaseRepository __repository = new BaseRepository();
        //private string __ParentFunctionCd;
        //public string ParentFunctionCd { get { return __ParentFunctionCd; } set { Set(() => ParentFunctionCd, ref __ParentFunctionCd, value); LoadControl(); } }


        private IMarketingRepository __repository;

        public TeamAnalysisViewModel(IMarketingRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.TEAMANALYSIS;
            ModuleTitle = Lang.typeTeamAnalysis_Core;
            TitleName = Lang.typeTeamAnalysis_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override void Run_SearchCommand() {
            LoadData();

            base.Run_SearchCommand();
        }

        private void LoadData() {
            LoadChartDataFromDb(MDChartTeamAnalsyisGroupType.Team);
            LoadChartDataFromDb(MDChartTeamAnalsyisGroupType.Location);
            LoadChartData();
        }

        private async void LoadChartDataFromDb(MDChartTeamAnalsyisGroupType pGroupType) {
            try {
                GetMD_AgentLocationDataAnalysisRt _rt = new GetMD_AgentLocationDataAnalysisRt() {
                    pGroupType = pGroupType.ToString(),
                    pYearMth = _spvm.UcDateVM.wYearMth
                };

                GetMD_AgentLocationDataAnalysisRp _rp = await __repository.GetMD_AgentLocationDataAnalysis(_rt);

                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        LoadCharXYBarData(new List<GetMD_AgentLocationDataAnalysisResult>(_rp.wLst), pGroupType);
                        LoadChartPieData(new List<GetMD_AgentLocationDataAnalysisResult>(_rp.wLst), pGroupType);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }

            //try {
            //    GetMD_AgentLocationDataAnalysisDtlRt _rt = new GetMD_AgentLocationDataAnalysisDtlRt() {
            //        pYearMth = _spvm.UcDateVM.wYearMth
            //    };

            //    GetMD_AgentLocationDataAnalysisDtlRp _rp = await __repository.GetMD_AgentLocationDataAnalysisDtl(_rt);

            //    if (_rp.msg == "OK") {
            //        if (_rp.wRecordCount > 0) {
            //            MD_AgentLocationDataAnalysisDtlList = new List<GetMD_AgentLocationDataAnalysisDtlResult>(_rp.wLst);
            //        }
            //    } else {
            //        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            //    }
            //} catch (System.Exception _ex) {
            //    ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            //}
        }

        private UcChartPieViewModel _UcChartPieAccountMainStructureVM;
        public UcChartPieViewModel UcChartPieAccountMainStructureVM {
            get {
                if (_UcChartPieAccountMainStructureVM == null) {
                    _UcChartPieAccountMainStructureVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtAccountMainStructure,
                        ColorOptList = MDChartAccountStructureColorOptLst.OptionsColor,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };
                }
                return _UcChartPieAccountMainStructureVM;
            }
        }


        private async void LoadChartData() {
            //List<GetMD_AgentDataAnalysisResult> _dataList = ChartDbDemoRepository.GetMD_AgentDataAnalysis();
            //LoadChartPieData(_dataList, MDChartTabType.Achieve);
            //LoadChartPieData(_dataList, MDChartTabType.Contact);
            //LoadChartPieData(_dataList, MDChartTabType.Marker);
            //LoadChartPieData(_dataList, MDChartTabType.PlaceIn);
            //LoadChartPieData(_dataList, MDChartTabType.AccountStructure);
            //LoadCharXYBarData(_dataList, MDChartTabType.Achieve);
            //LoadCharXYBarData(_dataList, MDChartTabType.Marker);
            //LoadCharXYBarData(_dataList, MDChartTabType.Contact);
            //LoadChartXYRollingWinLossData(ChartDbDemoRepository.GetMD_AgentRollingAndWinLossRank());
            //// TopAccountData = ChartDbUtil.GetMDTopAccountData(_dataList);
            //LoadTopInfoData();


            //List<GetMD_AgentDataAnalysisResult> _dataList = ChartDbDemoRepository.GetMD_AgentDataAnalysis();
            //UcChartPieAccountMainStructureVM.PieDataList = _dataList;

            UcChartSidebySideStackedBarVM.DataList = UcChartSidebySideStackedBarVM.GetDemoList();
        }

        private void LoadChartPieData<T>(T pDataList, MDChartTeamAnalsyisGroupType pGroupType) {
            if (pGroupType == MDChartTeamAnalsyisGroupType.Location) {
                List<GetMD_AgentLocationDataAnalysisResult> _dataList = new List<GetMD_AgentLocationDataAnalysisResult>();
                if (pDataList is List<GetMD_AgentLocationDataAnalysisResult>)
                    _dataList = pDataList as List<GetMD_AgentLocationDataAnalysisResult>;
                UcChartPieLocationVM.PieDataList = ChartDbUtil.GetChartPieDataList(_dataList);
            }
        }

        private void LoadCharXYBarData<T>(T pDataList, MDChartTeamAnalsyisGroupType pGroupType) {
            if (pGroupType == MDChartTeamAnalsyisGroupType.Team) {
                List<GetMD_AgentLocationDataAnalysisResult> _dataList = new List<GetMD_AgentLocationDataAnalysisResult>();
                if (pDataList is List<GetMD_AgentLocationDataAnalysisResult>)
                    _dataList = pDataList as List<GetMD_AgentLocationDataAnalysisResult>;
                UcChartXYBarTeamVM.BarDataList = ChartDbUtil.GetXYBarDataList(_dataList);
            }
        }

        /* temp

        private List<GetFunctionSearchPanelResult> __SearchPanelData = new List<GetFunctionSearchPanelResult>();
        public List<GetFunctionSearchPanelResult> SearchPanelData { get { return __SearchPanelData; } set { Set(() => SearchPanelData, ref __SearchPanelData, value); } }


        private ObservableCollection<SearchPanelV2ControlModel> __FilterControl = new ObservableCollection<SearchPanelV2ControlModel>() { };
        public ObservableCollection<SearchPanelV2ControlModel> FilterControl {
            get {
                return __FilterControl;
            }
            set { Set(() => FilterControl, ref __FilterControl, value); }
        }


        private long? __PendingControlID = 0;
        public long? PendingControlID { get { return __PendingControlID; } set { Set(() => PendingControlID, ref __PendingControlID, value); AddControl(value); } }

        public List<Option> PendingControlLst {
            get {
                List<Option> _rtn = new List<Option>();

                foreach (var item in SearchPanelData) {
                    if (FilterControl.Where(q => q.wFieldName == item.wFieldName).Count() == 0) {
                        _rtn.Add(new Option() { KeyID = item.RowID, Title = item.wDisplayText });
                    }
                }

                VisPendingControl = (_rtn.Count() != 0);
                PendingControlID = 0;

                return _rtn;
            }
        }

        private bool __VisPendingControl = true;
        public bool __CanVisPendingControl = true;
        public bool VisPendingControl { get { return __VisPendingControl && __CanVisPendingControl; } set { Set(() => VisPendingControl, ref __VisPendingControl, value); } }

        //--Function----------------------------------------------------------------------
        private void LoadControl() {
            LoadData(__ParentFunctionCd);

            UpdateDisplayText(SearchPanelData);

            foreach (var item in SearchPanelData.Where(q => q.wVisDefault == 'Y')) {
                AddControl(item);
            }

            RaisePropertyChanged("PendingControlLst");
        }
        private void LoadData(string pFunctionCd) {
            try {
                GetFunctionSearchPanelRp _u = __repository.GetFunctionSearchPanel(new GetFunctionSearchPanelRt() { pFunctionCd = pFunctionCd });

                if (_u.msg == "OK") {
                    SearchPanelData = new List<GetFunctionSearchPanelResult>(_u.wLst);
                    InitDefaultFilter();
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }
        }

        private void AddControl(long? pRowID) {
            if (pRowID != null && pRowID != 0) {
                AddControl(SearchPanelData.Where(q => q.RowID == pRowID).FirstOrDefault());
            }
        }
        private void AddControl(GetFunctionSearchPanelResult pData) {
            try {
                if (FilterControl.Where(q => q.wFieldName == pData.wFieldName).Count() == 0) {

                    SearchPanelV2ControlViewModel _SPV2CtlVM = new SearchPanelV2ControlViewModel() {
                        ControlData = pData,
                        ValueText = pData.wDefaultValue,
                        ControlType = pData.wType,
                        ControlText = pData.wDisplayText,
                        VisCondition = pData.wHasCondition == 'Y',
                        ValueCondition = (pData.wHasCondition == 'N' || string.IsNullOrEmpty(pData.wCondition)) ? "EQUAL" : pData.wCondition,


                    };

                    FilterControl.Add(new SearchPanelV2ControlModel() {
                        wFieldName = pData.wFieldName,
                        wType = pData.wType,
                        VisDelBtn = pData.wCanHidden == 'Y',
                        SPV2CtlVM = _SPV2CtlVM
                    });


                }
                RaisePropertyChanged("FilterControl");
                RaisePropertyChanged("PendingControlLst");
            } catch (Exception _ex) {

                throw;
            }
        }


        private List<KeyValuePair<string, string>> __defaultFilterList = new List<KeyValuePair<string, string>>();
        public void AddControl(string pFieldName, string pValue) {
            //外面傳過來要初始化的Filter，還沒有Load到值 ，則要等到Load完Data再處理
            if (SearchPanelData == null || SearchPanelData.Count() == 0) {

                if (__defaultFilterList.Where(s => s.Key == pFieldName).Count() == 0) {
                    __defaultFilterList.Add(new KeyValuePair<string, string>(pFieldName, pValue));
                }
            } else {
                GetFunctionSearchPanelResult _data = SearchPanelData.Where(q => q.wFieldName == pFieldName).FirstOrDefault();
                if (_data != null) {
                    _data.wDefaultValue = pValue;
                    AddControl(_data);
                }
            }
        }

        public void ClearControl() {
            List<string> _filterLst = FilterControl.Select(s => s.wFieldName).ToList();
            foreach (string _fieldName in _filterLst) {
                if (FilterControl.Where(q => q.wFieldName == _fieldName).Count() > 0) {
                    FilterControl.Remove(FilterControl.Where(q => q.wFieldName == _fieldName).FirstOrDefault());
                }
            }
            RaisePropertyChanged("PendingControlLst");
        }
        /// <summary>
        /// 
        /// </summary>
        private void InitDefaultFilter() {
            if (__defaultFilterList == null || __defaultFilterList.Count() == 0) {
                return;
            }
            foreach (var keyValue in __defaultFilterList) {
                AddControl(keyValue.Key, keyValue.Value);
            }
        }

        private void DelControl(SearchPanelV2ControlModel pData) {
            if (FilterControl.Where(q => q.wFieldName == pData.wFieldName).Count() > 0) {
                FilterControl.Remove(FilterControl.Where(q => q.wFieldName == pData.wFieldName).FirstOrDefault());
            }
            RaisePropertyChanged("PendingControlLst");
        }

        public static XmlDocument ToXML<T>(List<T> pList, string pRootName = "DataSet", string pElementName = "Record") where T : class {
            T _t = (T)Activator.CreateInstance(typeof(T));
            var _tp = from ps in _t.GetType().GetProperties()
                      where ps.CanWrite
                      select ps;

            // string _xrecTemplate = "{0}=\"{1}\"";

            XmlDocument _xdoc = new XmlDocument();
            XmlNode _rootNode = _xdoc.CreateElement(pRootName);
            _xdoc.AppendChild(_rootNode);
            try {
                foreach (var _rec in pList) {
                    XmlNode _recNode = _xdoc.CreateElement(pElementName);
                    foreach (var _fld in _tp) {
                        if (_fld.GetValue(_rec, null) != null) {
                            XmlAttribute _attribute = _xdoc.CreateAttribute(_fld.Name);
                            if (_fld.GetValue(_rec, null) is DateTime)
                                _attribute.Value = ((DateTime)_fld.GetValue(_rec, null)).ToString("yyyy-MM-dd HH:mm:ss.ffffff");
                            else if (_fld.GetValue(_rec, null) is Byte[])
                                _attribute.Value = (_fld.GetValue(_rec, null) as Byte[] == null) ? null : Convert.ToBase64String(_fld.GetValue(_rec, null) as Byte[]);
                            else
                                _attribute.Value = _fld.GetValue(_rec, null).ToString();
                            _recNode.Attributes.Append(_attribute);
                        }
                    }
                    _rootNode.AppendChild(_recNode);
                }
                System.Diagnostics.Debug.WriteLine(_xdoc.InnerXml);
                return _xdoc;
            } catch (Exception ex) {
                throw ex;
            }
        }

        public XElement GetSearchXML() {
            List<SearchPanelResult> _result = new List<SearchPanelResult>();
            foreach (var item in __FilterControl) {

                SearchPanelResult _resultItem = new SearchPanelResult() {
                    wFieldName = item.wFieldName,
                    wType = item.wType,
                    wCondition = item.SPV2CtlVM.ValueCondition,
                    wValue = item.SPV2CtlVM.ValueText
                };

                if (item.wType == "DATE") {
                    _resultItem.wValue = item.SPV2CtlVM.UcDateVM.wDate == null ? "" : ((DateTime)item.SPV2CtlVM.UcDateVM.wDate).ToString("yyyy-MM-dd HH:mm:ss");
                } else if (item.wType == "DATE_RANGE") {
                    _resultItem.wValue = item.SPV2CtlVM.UcDateVM.wDate == null ? "" : ((DateTime)item.SPV2CtlVM.UcDateVM.wDate).ToString("yyyy-MM-dd HH:mm:ss");
                    _resultItem.wValue_TO = item.SPV2CtlVM.UcDateVM_TO.wDate == null ? "" : ((DateTime)item.SPV2CtlVM.UcDateVM_TO.wDate).ToString("yyyy-MM-dd HH:mm:ss");
                } else if (item.wType == "DATETIME") {
                    _resultItem.wValue = item.SPV2CtlVM.UcDateVM.wDateTime == null ? "" : ((DateTime)item.SPV2CtlVM.UcDateVM.wDateTime).ToString("yyyy-MM-dd HH:mm:ss");
                } else if (item.wType == "DATETIME_RANGE") {
                    _resultItem.wValue = item.SPV2CtlVM.UcDateVM.wDateTime == null ? "" : ((DateTime)item.SPV2CtlVM.UcDateVM.wDateTime).ToString("yyyy-MM-dd HH:mm:ss");
                    _resultItem.wValue_TO = item.SPV2CtlVM.UcDateVM_TO.wDateTime == null ? "" : ((DateTime)item.SPV2CtlVM.UcDateVM_TO.wDateTime).ToString("yyyy-MM-dd HH:mm:ss");
                } else if (item.wType == "YEAR") {
                    _resultItem.wValue = item.SPV2CtlVM.UcDateVM.wYear == null ? "" : item.SPV2CtlVM.UcDateVM.wYear;
                } else if (item.wType == "YEARMTH") {
                    if (item.wFieldName == "wYearMth") {
                        _resultItem.wValue = item.SPV2CtlVM.UcDateVM.wYearMth == null ? "" : item.SPV2CtlVM.UcDateVM.wYearMth;
                    } else {
                        _resultItem.wValue = item.SPV2CtlVM.UcDateVM.wYear == null ? "" : item.SPV2CtlVM.UcDateVM.wYear;
                    }

                } else if (item.wType == "NUM") {
                    int? _rtnnum = item.SPV2CtlVM.ValueInt;
                    _resultItem.wValue = _rtnnum == null ? "" : _rtnnum.ToString();
                } else if (item.wType == "NUM10K") {
                    int? _rtnnum = item.SPV2CtlVM.ValueInt;
                    if (_rtnnum != null) {
                        _rtnnum = _rtnnum * 10000;
                    }
                    _resultItem.wValue = _rtnnum == null ? "" : _rtnnum.ToString();
                } else if (item.wType == "NUM_RANGE") {

                    int? _rtnnum = item.SPV2CtlVM.ValueInt;
                    int? _rtnnum_TO = item.SPV2CtlVM.ValueInt_TO;
                    _resultItem.wValue = _rtnnum == null ? "" : _rtnnum.ToString();
                    _resultItem.wValue_TO = _rtnnum_TO == null ? "" : _rtnnum_TO.ToString();

                } else if (item.wType == "NUM_RANGE10K") {
                    int? _rtnnum = item.SPV2CtlVM.ValueInt;
                    if (_rtnnum != null) {
                        _rtnnum = _rtnnum * 10000;
                    }
                    _resultItem.wValue = _rtnnum == null ? "" : _rtnnum.ToString();

                    int? _rtnnum_TO = item.SPV2CtlVM.ValueInt_TO;
                    if (_rtnnum_TO != null) {
                        _rtnnum_TO = _rtnnum_TO * 10000;
                    }
                    _resultItem.wValue_TO = _rtnnum_TO == null ? "" : _rtnnum_TO.ToString();

                } else if (new string[] { "COMBOBOX", "LIST_S" }.Contains(item.wType)) {
                    _resultItem.wValue = item.SPV2CtlVM.UcListVM.SelectedValue;
                } else if (new string[] { "LIST_M", "LIST_CB", "LIST_CL" }.Contains(item.wType)) {
                    _resultItem.wValue = "";
                    foreach (var List_M_selectedItem in item.SPV2CtlVM.UcListVM.ItemList.Where(q => q.IsSelected == true)) {
                        _resultItem.wValue = _resultItem.wValue + (string.IsNullOrEmpty(_resultItem.wValue) ? "" : ",") + List_M_selectedItem.Key;
                    }
                } else if (item.wType == "UC_AGENT") {
                    _resultItem.wValue = item.SPV2CtlVM.UcAgentVM.wAgentCodeIn;
                }

                _result.Add(_resultItem);
            }

            XElement pXML = null;
            string _pXMLStr = ToXML<SearchPanelResult>(_result).InnerXml;
            pXML = XElement.Parse(_pXMLStr);

            return pXML;

        }

        private void UpdateDisplayText(List<GetFunctionSearchPanelResult> pData) {
            ResourceManager _rm = new ResourceManager(typeof(Lang));
            foreach (var item in pData) {
                item.wDisplayText = string.IsNullOrEmpty(_rm.GetString(item.wFieldText)) ? item.wFieldText : _rm.GetString(item.wFieldText);
            }

        }




        //------------------------------------------------------------------------

        private ICommand __DelCommand;
        public ICommand DelCommand {
            get {
                if (__DelCommand == null) {
                    __DelCommand = new RelayCommand<object>((param) => DelControl((SearchPanelV2ControlModel)param));
                }
                return __DelCommand;
            }
        }

    }

    public class SearchPanelV2ControlModel {
        private string _wFieldName = "";
        public string wFieldName { get { return _wFieldName; } set { _wFieldName = value; } }
        private string _wType = "";
        public string wType { get { return _wType; } set { _wType = value; } }
        private bool _VisDelBtn = false;
        public bool VisDelBtn { get { return _VisDelBtn; } set { _VisDelBtn = value; } }
        public SearchPanelV2ControlViewModel SPV2CtlVM { get; set; }
    }
   
    */
    }
}