using CRM.Agent.AgentService;
using CRM.Agent.Service;
using CRM.Agent.View;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace CRM.Agent.ViewModel {
    public class AccountRelationshipsAnalysisLstViewModel : ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            __spvm.Cleanup();
            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AccountRelationshipsAnalysisLstViewModel>(TypeKey);
            /**************************************************************/
        }
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.ACCOUNTRELATIONSHIPSANALYSIS;
            ModuleTitle = "ACCOUNTRELATIONSHIPSANALYSISLSTVIEW";
            TitleName = Lang.typeACCOUNTRELATIONSHIPSANALYSIS_Core;
            base.Set_ViewModel();
        }

        public AccountRelationshipsAnalysisLstViewModel(IAgentRepository pRepository) {
            __repository = pRepository;
            ShowNameColumnCommand = new RelayCommand(OnShowNameColumnCommand);

        }
        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            //LoadData();
            base.Preload();
        }

        #region Private Properties
        private ObservableCollection<Option> __statusLst;
        private IAgentRepository __repository;
        private ObservableCollection<GetAccountRelationshipAnalysisLstResult> __accountRelationshipAnalysisResult;
        #endregion

        #region Public properties
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
            }
        }

        public ObservableCollection<Option> __accountType;
        public ObservableCollection<Option> AccountType {
            get { return this.__accountType; }
            set {
                Set(() => AccountType, ref __accountType, value);
            }
        }


        public ObservableCollection<Option> __accountCategory;
        public ObservableCollection<Option> AccountCategory {
            get { return this.__accountCategory; }
            set {
                Set(() => AccountCategory, ref __accountCategory, value);
            }
        }


        public ObservableCollection<Option> __level;
        public ObservableCollection<Option> Level {
            get { return this.__level; }
            set {
                Set(() => Level, ref __level, value);
            }
        }
        public ObservableCollection<GetAccountRelationshipAnalysisLstResult> AccountRelationshipAnalysisResult {
            get { return __accountRelationshipAnalysisResult; }
            set { Set(() => AccountRelationshipAnalysisResult, ref __accountRelationshipAnalysisResult, value); }
        }
        #endregion

        #region Command
        private ICommand __editRelationship;
        public ICommand editRelationship {
            get {
                if (__editRelationship == null)
                    __editRelationship = new RelayCommand<object>((param) => EditRelationship(param));
                return __editRelationship;
            }
        }

        public RelayCommand ShowNameColumnCommand { get; private set; }

        private bool __VisNameColumn = false;

        public bool VisNameColumn {
            get { return __VisNameColumn; }
            set { Set(() => VisNameColumn, ref __VisNameColumn, value); }
        }

        private void EditRelationship(object pRecord) {
            GetAccountRelationshipAnalysisLstResult result = pRecord as GetAccountRelationshipAnalysisLstResult;
            ModelBase _param = new ModelBase() { bAgentCodeIn = result.wAgentCodeIn, bData = new object(), bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.BOOKINGSHOWTICKETLST };
            CreatePopup(typeof(AccountRelationshipsAnalysisDtlView), "", _param, true, ActionType.UPDATE);
            LoadData();
        }


        #region ResetCommand
        public override void Run_ResetCommand() {
            __spvm?.Reset();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }
        #endregion

        #endregion

        #region UcPagerVM

        private UcPagerViewModel __UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    if (SearchStr_Org != __spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadData();
                    }
                    break;
            }
        }



        #endregion

        #region Search command
        private SearchPanelViewModel __spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();

                    LoadOption();
                    //戶口
                    __spvm.SearchPanelModel.Add(
                       new SearchPanelModel {
                           pControl = SearchControl.AgentCode,
                           pSeq = 1,
                           pVisibility = true,
                           pParentPanel = ParentPanel.NormalPanel,
                       });
                    __spvm.UcAgentCodeVM.wAgentCodeMinWidth = 100;

                    //戶口層級
                    __spvm.SearchPanelModel.Add(
                       new SearchPanelModel {
                           pControl = SearchControl.Text1,
                           pSeq = 2,
                           pVisibility = true,
                           pParentPanel = ParentPanel.NormalPanel,
                           pUcList_ItemList = Level.ToList(),
                           pText_Text = Lang.wAgentLevel
                       });

                    //上線
                    __spvm.SearchPanelModel.Add(
                       new SearchPanelModel {
                           pControl = SearchControl.AgentCode2,
                           pSeq = 3,
                           pVisibility = true,
                           pParentPanel = ParentPanel.NormalPanel,
                           pAgentCode_Text = Lang.wUpLineAgent
                       });
                    __spvm.UcAgentCodeVM2.wAgentCodeMinWidth = 100;
                }
                return __spvm;
            }
        }

        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            SearchStr_Org = __spvm.GetSearchStr();
            LoadData();
            base.Run_SearchCommand();
        }
        #endregion

        #region Function 
        private void LoadOption() {
            IsBusy = true;
            try {
                //ObservableCollection<Option> _statusList = new ObservableCollection<Option>();
                //_statusList.Add(new Option { Title = string.Empty, Key = " " });
                //if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                //    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "COMMON_STATUS").ToList())
                //        _statusList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                //}
                //StatusLst = _statusList;

                //AccountCategory = Helper.Utils.GetRollsMaryLookupList("ACCT_AGENTTYPE");
                //AccountType = Helper.Utils.GetRollsMaryLookupList("AGENT_ACCT_TYPE");
                Level = Helper.Utils.GetRollsMaryLookupWithSeqNo("AGENTLEVEL");

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadData() {
            IsBusy = true;
            try {
                GetAccountRelationshipAnalysisLstRt _rt = new GetAccountRelationshipAnalysisLstRt() {
                    bPageNum = __UcPagerVM.PageNum,
                    bPageSize = __UcPagerVM.PageSize,
                    bIp = LoginInfo.wCurrentIp

                };

                if (__spvm.UcAgentCodeVM.AgentData != null) {
                    _rt.pAgentCodeIn = __spvm.UcAgentCodeVM.AgentData.wAgentCodeIn;
                }

                if (__spvm.UcAgentCodeVM2.AgentData != null) {
                    _rt.pLvlAgentCodeIn = __spvm.UcAgentCodeVM2.AgentData.wAgentCodeIn;
                }

                int _level = 0;
                if (int.TryParse(__spvm.wText1Text, out _level))
                    _rt.pAgentLevel = _level;

                GetAccountRelationshipAnalysisLstRp _u = await __repository.GetAccountRelationshipAnalysisLstAsync(_rt);

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetAccountRelationshipAnalysisLstResult[] _lst = _u.wLst;
                        string _sort = __UcPagerVM.SortParam ?? "";

                        AccountRelationshipAnalysisResult = new ObservableCollection<GetAccountRelationshipAnalysisLstResult>(_lst);
                        __UcPagerVM.RecordCount = AccountRelationshipAnalysisResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                    } else {
                        __UcPagerVM.RecordCount = 0;
                        if (AccountRelationshipAnalysisResult != null)
                            AccountRelationshipAnalysisResult.Clear();

                        __UcPagerVM.RecordCount = 0;
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType == "SEARCH_SECRET" && pFunctionCd == ViewModelCode.ACCOUNTRELATIONSHIPSANALYSIS) {
                if (pParam.bType == "ShowNameColumn") {
                    VisNameColumn = true;
                    return;
                }
            }
        }

        private void OnShowNameColumnCommand() {

            if (!VisNameColumn) {

                SearchStr = "戶口/客人/推廣 - 戶口關係分析列表 - 中文名字";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.ACCOUNTRELATIONSHIPSANALYSIS, bType = "ShowNameColumn" }, ViewModelCode.ACCOUNTRELATIONSHIPSANALYSIS);

                SearchStr = "";

            }
        }


        #endregion
    }
}
