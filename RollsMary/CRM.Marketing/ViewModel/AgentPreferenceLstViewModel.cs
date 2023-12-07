using CRM.Marketing.MarketingService;
using CRM.Marketing.Model;
using CRM.Marketing.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.ComponentModel;
using System.Linq;

namespace CRM.Marketing.ViewModel {

    public class AgentPreferenceLstViewModel : ViewModelBase {
        /// <summary>
        /// Cleanup Action
        /// </summary>
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__UcAgentVM != null) {
                __UcAgentVM.Reset();
                __UcAgentVM = null;
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AgentPreferenceLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private string __agentPerson;
        private DataList<GetAgentPersonByAgentCodeInResult> __agentPersonByAgentCodeInData;
        private DataList<Option> __agentPersonLst;
        private DataList<GetAgentPreferenceByRefTableResult> __agentPreferenceByRefTableData;
        private DataList<GetPreferenceOptionsLstResult> __preferenceOptionsData;
        private long __pRefid;
        private string __pRefTable;
        private IMarketingRepository __repository;

        /// <summary>
        /// Property tabControlLst stored all level of tab elements.
        /// </summary>
        private DataList<TabElementViewModel> __tabControlLst;

        #endregion private properties

        #region public property
        public AgentPreferenceLstViewModel(IMarketingRepository pRepository) {
            __repository = pRepository;
        }

        /// <summary>
        /// AgentPerson is used as a key in Combobox. The key composed of pRefTable and pRefRid. Its format is pRefTable + "_" + pRefRid
        /// </summary>
        public string AgentPerson {
            get { return __agentPerson; }
            set {
                Set(() => AgentPerson, ref __agentPerson, value);
                if (!string.IsNullOrEmpty(value))
                    Run_SearchCommand();
            }
        }
        private string _ParaInAgentPerson;
        public string ParaInAgentPerson {
            get { return _ParaInAgentPerson; }
            set {
                Set(() => ParaInAgentPerson, ref _ParaInAgentPerson, value);

            }
        }

        public DataList<GetAgentPersonByAgentCodeInResult> AgentPersonByAgentCodeInData {
            get { return __agentPersonByAgentCodeInData; }
            set { Set(() => AgentPersonByAgentCodeInData, ref __agentPersonByAgentCodeInData, value); }
        }

        /// <summary>
        /// AgentPersonLst will be used as a comobo box item source, its key is composed of pRefTable + "_" + pRefRid
        /// </summary>
        public DataList<Option> AgentPersonLst {
            get { return __agentPersonLst; }
            set { Set(() => AgentPersonLst, ref __agentPersonLst, value); }
        }

        public DataList<GetAgentPreferenceByRefTableResult> AgentPreferenceByRefTableData {
            get { return __agentPreferenceByRefTableData; }
            set { Set(() => AgentPreferenceByRefTableData, ref __agentPreferenceByRefTableData, value); }
        }

        public DataList<GetPreferenceOptionsLstResult> PreferenceOptionsData {
            get { return __preferenceOptionsData; }
            set { Set(() => PreferenceOptionsData, ref __preferenceOptionsData, value); }
        }

        public DataList<TabElementViewModel> TabControlLst {
            get { return __tabControlLst; }
            set { Set(() => TabControlLst, ref __tabControlLst, value); }
        }

        #endregion public property

        #region Function
        public override void Preload() {
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            //Set_CommandEnable(CommandLst.SaveCommand, true);

            loadUcAgentVM();
            loadTabItem();
            SetTabControl();

            if (ParamIn != null) {
                UcAgentVM.wAgentCodeIn = ParamIn.bAgentCodeIn;
                __pRefid = ParamIn.bRowID;

                Run_SearchCommand();

                // UcAgentVM.wIsEnabled = false;
            }

            base.Preload();
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.AGENTPREFERENCELST;
            ModuleTitle = "AGENTPREFERENCELST";
            TitleName = Lang.typeCRM_AgentPreferenceLST_Core;
            base.Set_ViewModel();
        }

        /// <summary>
        /// Create Agent Preference Array
        /// </summary>
        /// <returns>Agent Preference Array</returns>
        private GetAgentPreferenceByRefTableResult[] CreateAgentPreferenceArray() {
            //A list stored all elements of GetAgentPreferenceByAgentCodeInResult type
            DataList<GetAgentPreferenceByRefTableResult> _lst = new DataList<GetAgentPreferenceByRefTableResult>();

            //Call a recursive method to make a agent preference list
            CreateAgentPreferenceRecursion(TabControlLst, __pRefTable, __pRefid, (long)(base.UpdateUserRid ?? 0), DateTime.Now, _lst, 0);

            //Convert list to array
            return _lst.ToArray();
        }

        /// <summary>
        /// /Create Agent Preference List through recursion
        /// </summary>
        /// <param name="pTabControlLst"> _pTabControlLst Stored all level of tab elements.</param>
        /// <param name="_pAgentCode"> Agent Code</param>
        /// <param name="_pCrtBy">Create By</param>
        /// <param name="pCrtDt">Create Date</param>
        /// <param name="pLst">Returned List</param>
        /// <param name="pLevel">Tab Level is used to avoid topic/label will be inserted</param>
        private void CreateAgentPreferenceRecursion(DataList<TabElementViewModel> pTabControlLst, string pRefTable, long pRefRid, long _pCrtBy, System.DateTime pCrtDt, DataList<GetAgentPreferenceByRefTableResult> pLst, int pLevel) {
            try {
                //Preference Code
                string _pPreferenceCd;
                //Element Value
                string _pValue;
                //Record State
                string _pRecordState;
                //Is TextInput
                char _pIsTextInput;
                //Status
                char _pStatus;
                // A Single Unit of GetAgentPreferenceByAgentCodeInResult
                GetAgentPreferenceByRefTableResult _pAgentPreferenceByAgentCodeInData;

                if (pTabControlLst != null && pTabControlLst.Count() > 0) {
                    // Traverse all elements which are under the specific parent code
                    foreach (TabElementViewModel _tabitem in pTabControlLst) {
                        if ((_tabitem.ContentLst == null || _tabitem.ContentLst.Count() == 0) && (_tabitem.Element.wParentCd != "")) {
                            _pPreferenceCd = _tabitem.Element.wPreferenceCd;
                            _pValue = _tabitem.ElementValue ?? "";
                            _pIsTextInput = _tabitem.Element.wIsTextInput;
                            _pStatus = _tabitem.Element.wStatus;

                            //Determine which recordstate should be by the existence of agent preferences
                            if (AgentPreferenceByRefTableData == null || AgentPreferenceByRefTableData.Count <= 0)
                                //New Agent preference data
                                _pRecordState = Utils.ParseActionType(ActionType.INSERT).ToString();
                            else
                                //Determine which recordstate should be by the existence of the preference row
                                //Existed : Update the row
                                //Else : Insert a new row,
                                _pRecordState = AgentPreferenceByRefTableData.Any(obj => obj.wRefTable == pRefTable && obj.wRefRid == pRefRid && obj.wPreferenceCd == _pPreferenceCd) ? Utils.ParseActionType(ActionType.UPDATE).ToString() : Utils.ParseActionType(ActionType.INSERT).ToString();

                            //Inserted/Updated Data must be entry
                            if (pLevel == 2 && _pIsTextInput == 'Y' || pLevel > 2) {
                                //Determine record should be inserted or updated
                                if (_pRecordState == Utils.ParseActionType(ActionType.INSERT).ToString()) {
                                    //Create a new agent preference record
                                    _pAgentPreferenceByAgentCodeInData = new GetAgentPreferenceByRefTableResult() {
                                        wRefTable = pRefTable,
                                        wRefRid = pRefRid,
                                        wPreferenceCd = _pPreferenceCd,
                                        wValue = _pValue,
                                        wStatus = _pStatus,
                                        wCrtDt = pCrtDt,
                                        wCrtBy = _pCrtBy,
                                        RecordState = _pRecordState
                                    };
                                    pLst.Add(_pAgentPreferenceByAgentCodeInData);
                                } else if (_pRecordState == Utils.ParseActionType(ActionType.UPDATE).ToString()) {
                                    //Find the existing row
                                    _pAgentPreferenceByAgentCodeInData = AgentPreferenceByRefTableData.Where(obj => obj.wRefTable == pRefTable && obj.wRefRid == pRefRid && obj.wPreferenceCd == _pPreferenceCd).FirstOrDefault();
                                    //Change value
                                    _pAgentPreferenceByAgentCodeInData.wValue = _pValue;
                                    _pAgentPreferenceByAgentCodeInData.wUpdDt = pCrtDt;
                                    _pAgentPreferenceByAgentCodeInData.wUpdBy = _pCrtBy;
                                    _pAgentPreferenceByAgentCodeInData.RecordState = _pRecordState;
                                    pLst.Add(_pAgentPreferenceByAgentCodeInData);
                                }
                            }
                        } else {
                            //Parameter _pLevel is used to avoid topic/label will be inserted, accelerate level
                            pLevel++;
                            CreateAgentPreferenceRecursion(_tabitem.ContentLst, pRefTable, pRefRid, _pCrtBy, pCrtDt, pLst, pLevel);
                            //Parameter _pLevel is used to avoid topic/label will be inserted, decelerate level
                            pLevel--;
                        }
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private void loadAgentPerson(string pAgentCodeIn) {
            try {
                DataList<Option> _agentListData = new DataList<Option>();
                GetAgentPersonByAgentCodeInLstRt _rt = new GetAgentPersonByAgentCodeInLstRt() {
                    pAgentCodeIn = pAgentCodeIn,
                    pLang = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };
                GetAgentPersonByAgentCodeInLstRp _u = __repository.GetAgentPersonByAgentCodeInLst(_rt);

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetAgentPersonByAgentCodeInResult[] _lst = _u.wLst;
                        string _key = "",
                            _title = "",
                            _wDescr = "";
                        bool _isSelected = false;

                        _lst = _lst.OrderBy(ob => ob.wType == "OWNER" ? 0 : 1).ToArray();

                        foreach (GetAgentPersonByAgentCodeInResult _item in _lst) {
                            _key = _item.wRefTable + "_" + _item.wRefRid;
                            _title = _item.wName;
                            _wDescr = AuthIdentityLst.Options.Where(x => x.Key == _item.wType).Select(x => x.Title).FirstOrDefault();
                            _isSelected = (_item.wType == "OWNER");

                            _agentListData.Add(new Option() { Key = _key, Title = _title, wDescr = _wDescr, IsSelected = _isSelected });
                        }

                        if (_agentListData.Count > 1) {
                            AgentPersonLst = _agentListData;
                            if (ParamIn != null) {
                                if (_lst.Where(x => x.wRefRid == ParamIn.bRowID).FirstOrDefault() != null)
                                    ParaInAgentPerson = _lst.Where(x => x.wRefRid == ParamIn.bRowID).FirstOrDefault().wRefTable + "_" + _lst.Where(x => x.wRefRid == ParamIn.bRowID).FirstOrDefault().wRefRid;
                            }

                        }

                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        /// <summary>
        /// Load tab control items value
        /// </summary>
        /// <param name="pActionType">Action Types, SAVE/SEARCH</param>
        private void loadData(ActionType pActionType) {
            try {
                GetAgentPreferenceByRefTableRt _rt = new GetAgentPreferenceByRefTableRt() {
                    pRefTable = __pRefTable,
                    pRefRid = __pRefid,
                    bIp = LoginInfo.wCurrentIp
                };
                GetAgentPreferenceByRefTableRp _u = __repository.GetAgentPreferenceByRefTable(_rt);

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetAgentPreferenceByRefTableResult[] _lst = _u.wLst;
                        AgentPreferenceByRefTableData = new DataList<GetAgentPreferenceByRefTableResult>(_lst);

                        //Two actions will use loadData, SAVE and SEARCH, only action SEARCH will assign value.
                        if (pActionType == ActionType.SEARCH) {
                            DataList<TabElementViewModel> _tabCtrlLst = TabControlLst;
                            loadElementValueRecursion(ref _tabCtrlLst);
                            TabControlLst = _tabCtrlLst;
                        }
                    } else {
                        if (AgentPreferenceByRefTableData != null)
                            AgentPreferenceByRefTableData.Clear();

                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);

                        if (pActionType == ActionType.SEARCH)
                            reSetData(TabControlLst);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);

                    if (pActionType == ActionType.SEARCH)
                        reSetData(TabControlLst);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);

                if (pActionType == ActionType.SEARCH)
                    reSetData(TabControlLst);
            }
        }

        /// <summary>
        /// Method loadElementValueRecursion gives agent preference values back to all controls
        /// </summary>
        /// <param name="pTabControlLst">_pTabControlLst Stored all level of tab elements.</param>
        private void loadElementValueRecursion(ref DataList<TabElementViewModel> pTabControlLst) {
            try {
                // Preference Code
                string _preferenceCd;
                // Agent Preference Value
                GetAgentPreferenceByRefTableResult _agentPreference = new GetAgentPreferenceByRefTableResult();

                if (pTabControlLst != null && pTabControlLst.Count > 0
                    && AgentPreferenceByRefTableData != null && AgentPreferenceByRefTableData.Count > 0) {
                    // Traverse all elements which are under the specific parent code
                    foreach (TabElementViewModel _tabitem in pTabControlLst) {
                        // Get Preference Code
                        _preferenceCd = _tabitem.Element.wPreferenceCd;
                        //Check such preference code already existed
                        _agentPreference = AgentPreferenceByRefTableData.Where(obj => obj.wPreferenceCd == _preferenceCd).FirstOrDefault();

                        //Assign value if preference code existed
                        if (_agentPreference != null)
                            _tabitem.ElementValue = _agentPreference.wValue;

                        //A child elements list
                        DataList<TabElementViewModel> _pTabItemContentLst = _tabitem.ContentLst;
                        //Call a recursive method to fetch child elements value
                        loadElementValueRecursion(ref _pTabItemContentLst);
                        //Give back to parent list
                        _tabitem.ContentLst = _pTabItemContentLst;
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        /// <summary>
        /// Used to traverse from top to bottom and fetch its own tab elements(Labels, Text boxes, Check box/Radio button selections)
        /// </summary>
        /// <param name="pPreferenceOptionsLstData">Preference Options Data</param>
        /// <param name="pPreferenceCd">Preference Code</param>
        /// <returns>List of Child Tab Element</returns>
        private DataList<TabElementViewModel> loadTabElementRecursion(DataList<GetPreferenceOptionsLstResult> pPreferenceOptionsLstData, string pPreferenceCd) {
            try {
                if (pPreferenceOptionsLstData != null && pPreferenceOptionsLstData.Count > 0) {
                    // _pItemLst stores a list of elements in each level
                    DataList<TabElementViewModel> _pItemLst = new DataList<TabElementViewModel>();
                    // Traverse all elements which are under the specific parent code
                    foreach (GetPreferenceOptionsLstResult _tabItem in pPreferenceOptionsLstData.Where(obj => obj.wParentCd == pPreferenceCd).OrderBy(obj => obj.wParentCd).ThenBy(obj => obj.wSeqNo).ToList()) {
                        if (_tabItem != null) {
                            // _psubItem is a single element unit
                            TabElementViewModel _psubItem = new TabElementViewModel();
                            // Store its property
                            _psubItem.Element = _tabItem;
                            // Re-call recursive method to find its child
                            _psubItem.ContentLst = loadTabElementRecursion(pPreferenceOptionsLstData, _tabItem.wPreferenceCd);
                            // Add item to list
                            _pItemLst.Add(_psubItem);
                        }
                    }
                    // Send back list
                    return _pItemLst;
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }

            return new DataList<TabElementViewModel>();
        }

        /// <summary>
        /// Dynamic load tab control items
        /// </summary>
        private void loadTabItem() {
            try {
                GetPreferenceOptionsLstRt _rt = new GetPreferenceOptionsLstRt() {
                    pStatus = 'A',
                    pPreferenceCd = "",
                    pLangCd = LoginInfo.wUsrSysLang,
                    pPageNum = 1,
                    pPageSize = int.MaxValue,
                    bIp = LoginInfo.wCurrentIp
                };
                GetPreferenceOptionsLstRp _u = __repository.GetPreferenceOptionsLst(_rt);

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetPreferenceOptionsLstResult[] _lst = _u.wLst;
                        PreferenceOptionsData = new DataList<GetPreferenceOptionsLstResult>(_lst);
                    }
                } else {
                    if (PreferenceOptionsData != null)
                        PreferenceOptionsData.Clear();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        /// <summary>
        /// TabControlLst values were cleaned up using recursion
        /// </summary>
        /// <param name="pTabControlLst">_pTabControlLst Stored all level of tab elements.</param>
        private void reSetData(DataList<TabElementViewModel> pTabControlLst) {
            if (pTabControlLst != null && pTabControlLst.Count > 0) {
                // Traverse all elements which are under the specific parent code
                foreach (TabElementViewModel _tabitem in pTabControlLst) {
                    //A child elements list
                    DataList<TabElementViewModel> _pTabControlSubLst = _tabitem.ContentLst;
                    //Clear element value
                    _tabitem.ElementValue = "";
                    //Call a recursive method to clear child elements value
                    reSetData(_pTabControlSubLst);
                }
            }
        }

        /// <summary>
        /// Method SetTabControl() is used for loading all elements in tab control, including tab item header, tab content controls, check boxes groups etc
        /// </summary>
        private void SetTabControl() {
            try {
                DataList<TabElementViewModel> _tabControlLst = new DataList<TabElementViewModel>();
                DataList<GetPreferenceOptionsLstResult> _pPreferenceOptionsDataCopy = PreferenceOptionsData;

                if (PreferenceOptionsData != null && PreferenceOptionsData.Count > 0) {
                    // Traverse each tab header, which header's parent code should be empty
                    foreach (GetPreferenceOptionsLstResult _tabItem in PreferenceOptionsData.Where(obj => obj.wParentCd == "").OrderBy(obj => obj.wParentCd).ThenBy(obj => obj.wSeqNo).ToList()) {
                        // _psubItem is a single element unit
                        TabElementViewModel _pSubItem = new TabElementViewModel() { Element = _tabItem, ElementValue = string.Empty, ContentLst = new DataList<TabElementViewModel>() };

                        // Call a recursive method to fetch all sub-elements
                        _pSubItem.ContentLst = loadTabElementRecursion(PreferenceOptionsData, _tabItem.wPreferenceCd);

                        // Add item to list
                        _tabControlLst.Add(_pSubItem);
                    }

                    // Send back list
                    TabControlLst = _tabControlLst;
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }
        #endregion Function

        #region Command

        public override void Run_ResetCommand() {
            AgentPersonLst = new DataList<Option>();
            AgentPerson = "";
            reSetData(TabControlLst);
            this.Cleanup();

            base.Run_ResetCommand();
        }

        public override void Run_SaveCommand() {
            try {
                if (string.IsNullOrEmpty(AgentPerson)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeCRM_AgentPreferenceLST_Core)));
                    return;
                }

                //Property AgentPerson stored a key of combobox. The key composed of pRefTable and pRefid
                __pRefTable = AgentPerson.Substring(0, AgentPerson.IndexOf("_"));
                __pRefid = Convert.ToInt64(AgentPerson.Substring(AgentPerson.IndexOf("_") + 1));


                loadData(ActionType.SAVE);
                SaveResults();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Custom Preference Form", ActionType.UPDATE.ToString(), ex.Message));
            }

            base.Run_SaveCommand();
        }

        public override void Run_SearchCommand() {
            if (string.IsNullOrEmpty(AgentPerson)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeCRM_AgentPreferenceLST_Core)));
                return;
            }

            //Property AgentPerson stored a key of combobox. The key composed of pRefTable and pRefid
            __pRefTable = AgentPerson.Substring(0, AgentPerson.IndexOf("_"));
            __pRefid = Convert.ToInt64(AgentPerson.Substring(AgentPerson.IndexOf("_") + 1));

            loadData(ActionType.SEARCH);
            base.Run_SearchCommand();
        }

        private void SaveResults() {
            try {
                SetAgentPreferenceRt _rt = new SetAgentPreferenceRt() { bIp = LoginInfo.wCurrentIp };
                GetAgentPreferenceByRefTableResult[] _lst = CreateAgentPreferenceArray();
                _rt.pLst = _lst;
                SetAgentPreferenceRp _rp = __repository.SetAgentPreference(_rt);

                if (_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                } else {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Custom Preference Form", ActionType.UPDATE.ToString(), _rp.msg));
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Custom Preference Form", ActionType.UPDATE.ToString(), ex.Message));
            }
        }
        #endregion Command

        #region UC
        private UcAgentViewModel __UcAgentVM;

        public UcAgentViewModel UcAgentVM {
            get {
                //Load when using control
                if (__UcAgentVM == null) {
                    __UcAgentVM = new UcAgentViewModel(this.FunctionCd);

                    __UcAgentVM.PropertyChanged += UcAgentVM_PropertyChanged;
                }
                return __UcAgentVM;
            }
        }

        private void UcAgentVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            if (e.PropertyName == "wAgentCodeIn") {
                UcAgentViewModel _ucAgentVM = sender as UcAgentViewModel;

                if (!string.IsNullOrEmpty(_ucAgentVM.wAgentCodeIn)) {
                    loadAgentPerson(_ucAgentVM.wAgentCodeIn);

                    // Please put Selected here, cannot put it inside loadAgentPerson
                    if (!string.IsNullOrEmpty(ParaInAgentPerson)) {
                        AgentPerson = AgentPersonLst.Where(obj => obj.Key == ParaInAgentPerson).Select(obj => obj.Key).FirstOrDefault();
                    } else {
                        AgentPerson = AgentPersonLst.Where(obj => obj.IsSelected).Select(obj => obj.Key).FirstOrDefault();
                    }
                } else if (AgentPersonLst != null)
                    AgentPersonLst = new DataList<Option>();
            }
        }

        private void loadUcAgentVM() {
            UcAgentVM.wIsEnabled = true;
            UcAgentVM.wAgentCodeText = Lang.txtAgentCode;
            UcAgentVM.IsPopup = false;
            UcAgentVM.IsShowAgentRemark = false;
        }
        #endregion UC

        private void OnClearOptions(object pRecord) {
            GetAgentPersonByAgentCodeInResult _data = pRecord as GetAgentPersonByAgentCodeInResult;

        }
    }
}