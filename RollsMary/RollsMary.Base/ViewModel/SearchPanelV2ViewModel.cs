using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Resources;
using System.Windows.Input;
using System.Xml;
using System.Xml.Linq;
using System.Xml.Serialization;

namespace RollsMary.Base.ViewModel {

    public class SearchPanelV2ViewModel : ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SearchPanelViewModel>(TypeKey);
        }

        private IBaseRepository __repository = new BaseRepository();
        private string __ParentFunctionCd;
        public string ParentFunctionCd { get { return __ParentFunctionCd; } set { Set(() => ParentFunctionCd, ref __ParentFunctionCd, value); LoadControl(); } }

        public SearchPanelV2ViewModel() { }
        public SearchPanelV2ViewModel(string pParentFunctionCd) {
            ParentFunctionCd = pParentFunctionCd;
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "SEARCHPANEL";
            ModuleTitle = "Search Panel";
        }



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
            try {
                List<string> _filterLst = FilterControl.Select(s => s.wFieldName).ToList();
                foreach (string _fieldName in _filterLst) {
                    if (FilterControl.Where(q => q.wFieldName == _fieldName).Count() > 0) {
                        FilterControl.Remove(FilterControl.Where(q => q.wFieldName == _fieldName).FirstOrDefault());
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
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

    [XmlType(TypeName = "row")]
    public class SearchPanelResult {

        [XmlAttribute(AttributeName = "wFieldName")]
        public string wFieldName { get; set; }

        [XmlAttribute(AttributeName = "wType")]
        public string wType { get; set; }

        [XmlAttribute(AttributeName = "wCondition")]
        public string wCondition { get; set; }

        [XmlAttribute(AttributeName = "wValue")]
        public string wValue { get; set; }

        [XmlAttribute(AttributeName = "wValue_TO")]
        public string wValue_TO { get; set; }
    }

    //public class mFunctionSearchPanel {

    //    public long RowID { get; set; }
    //    public int wSeq { get; set; }
    //    public string wFunctionCd { get; set; }
    //    /// <summary>
    //    /// search in lang.
    //    /// </summary>
    //    public string wFieldText { get; set; }
    //    public string wDisplayText { get; set; }
    //    public string wFieldName { get; set; }
    //    /// <summary>
    //    /// TEXT
    //    /// LIST
    //    /// DATE
    //    /// YEAR
    //    /// NUM
    //    /// </summary>
    //    public string wType { get; set; }
    //    /// <summary>
    //    /// DATE + NOW = TODAY
    //    /// YEAR + NOW = THIS YEAR
    //    /// </summary>
    //    public string wDefaultValue { get; set; }
    //    /// <summary>
    //    /// Y = Default Show Filter
    //    /// N = User can choose
    //    /// </summary>
    //    public char wVisDefault { get; set; }
    //    /// <summary>
    //    /// Y = User Can Hidden Filter
    //    /// N = Must Filter Value
    //    /// </summary>
    //    public char wCanHidden { get; set; }
    //    /// <summary>
    //    /// Y = Yes
    //    /// N = Default 'EQUAL'
    //    /// </summary>
    //    public char wHasCondition { get; set; }
    //    /// <summary>
    //    /// EQUAL
    //    /// LIKE
    //    /// IN
    //    /// NOTIN
    //    /// MORETHAN
    //    /// LESSTHAN
    //    /// </summary>
    //    public string wCondition { get; set; }
    //    public string wListOpt { get; set; }
    //    /// <summary>
    //    /// Y = Num will X 10000
    //    /// N = normal case
    //    /// </summary>
    //    public char wNum10K { get; set; }
    //    public char wStatus { get; set; }

    //}
}