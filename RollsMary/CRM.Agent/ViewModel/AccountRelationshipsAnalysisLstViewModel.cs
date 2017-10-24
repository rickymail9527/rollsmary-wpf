using CRM.Agent.AgentService;
using CRM.Agent.View;
using CRM.Agent.Service;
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
using System.Windows;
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
        }
        public override void Preload() {
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);
            LoadData();
            base.Preload();
        }

        #region Private Properties
        private ObservableCollection<Option> __statusLst;
        private IAgentRepository __repository;
        private ObservableCollection<GetAccountRelationshipAnalysisResult> __accountRelationshipAnalysisResult;
        #endregion

        #region Public properties
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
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
        public ObservableCollection<GetAccountRelationshipAnalysisResult> AccountRelationshipAnalysisResult {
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
        private void EditRelationship(object pRecord) {
            GetAccountRelationshipAnalysisResult result = pRecord as GetAccountRelationshipAnalysisResult;
            ModelBase _param = new ModelBase() { bAgentCodeIn = result.wAgentCodeIn, bData = new object(), bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.BOOKINGSHOWTICKETLST };
            CreatePopup(typeof(AccountRelationshipsAnalysisDtlView), "", _param, true, ActionType.UPDATE);
            LoadData();
        }


        #region ResetCommand
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
                __spvm.UcDateVM.wDate = null;
            }
            LoadData();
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
                    __UcPagerVM.PageSize = 999;
                    __UcPagerVM.PageNum = 1;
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
                    LoadData();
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

                    LoadStatus();

                    __spvm.SearchPanelModel.Add(
                       new SearchPanelModel {
                           pControl = SearchControl.AgentCode,
                           _pAgentCode_Text = Lang.wAccount,
                           pSeq = 1,
                           pVisibility = true,
                           pParentPanel = ParentPanel.NormalPanel
                       });

                    __spvm.UcAgentCodeVM.wAgentCodeMinWidth = 180;

                    __spvm.SearchPanelModel.Add(
                       new SearchPanelModel {
                           pControl = SearchControl.Text1,
                           pText_Text = Lang.wAccountId,
                           pVisibility = true,
                           pSeq = 2,
                           pParentPanel = ParentPanel.NormalPanel
                       });

                    __spvm.wTextMinWidth = 180;

                    __spvm.SearchPanelModel.Add(
                       new SearchPanelModel {
                           pControl = SearchControl.Text2,
                           pSeq = 3,
                           pVisibility = true,
                           pParentPanel = ParentPanel.NormalPanel,
                           pText_Text = Lang.wOldAccountNo
                       });

                    __spvm.SearchPanelModel.Add(
                  new SearchPanelModel {
                      pControl = SearchControl.Date,
                      pDate_DateText = Lang.wCreateDate,
                      pVisibility = true,
                      pSeq = 4,
                      pParentPanel = ParentPanel.NormalPanel,
                      pDateIsShowDate = true
                  });

                    __spvm.UcDateVM.wDateTextMinWidth = 180;

                    __spvm.SearchPanelModel.Add(
                       new SearchPanelModel {
                           pControl = SearchControl.UcList1,
                           pUcList_ItemListName = Lang.wAgentLevel,
                           pVisibility = true,
                           pSeq = 5,
                           pParentPanel = ParentPanel.NormalPanel,
                           pUcList_ItemList = Level.ToList(),
                           pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                           pUcList_ShowType = UcListShowType.ComboBox
                       });

                    __spvm.UcList1VM.wTextMinWidth = 180;

                    __spvm.SearchPanelModel.Add(
                       new SearchPanelModel {
                           pControl = SearchControl.UcList2,
                           pUcList_ItemListName = Lang.wAccountType,
                           pVisibility = true,
                           pSeq = 6,
                           pParentPanel = ParentPanel.NormalPanel,
                           pUcList_ItemList = AccountType.ToList(),
                           pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                           pUcList_ShowType = UcListShowType.ComboBox
                       });

                    __spvm.UcList2VM.wTextMinWidth = 180;

                    __spvm.SearchPanelModel.Add(
                    new SearchPanelModel {
                        pControl = SearchControl.UcList3,
                        pUcList_ItemListName = Lang.wAccountCategory,
                        pVisibility = true,
                        pSeq = 7,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = AccountCategory.ToList(),
                        pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                        pUcList_ShowType = UcListShowType.ComboBox
                    });

                    __spvm.UcList3VM.wTextMinWidth = 180;

                    __spvm.SearchPanelModel.Add(
                     new SearchPanelModel {
                         pControl = SearchControl.Text3,
                         pSeq = 8,
                         pVisibility = true,
                         pParentPanel = ParentPanel.NormalPanel,
                         pText_Text = Lang.wAccountCreateLocation
                     });

                    __spvm.SearchPanelModel.Add(
                    new SearchPanelModel {
                        pControl = SearchControl.Text4,
                        pSeq = 9,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pText_Text = Lang.wUpLineAgent
                    });

                    __spvm.SearchPanelModel.Add(
                    new SearchPanelModel {
                        pControl = SearchControl.UcList4,
                        pUcList_ItemListName = Lang.wStatus,
                        pVisibility = true,
                        pSeq = 10,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = StatusLst.ToList(),
                        pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                        pUcList_ShowType = UcListShowType.ComboBox
                    });
                    __spvm.UcList4VM.wTextMinWidth = 180;

                }
                return __spvm;
            }
        }

        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            LoadData();
            base.Run_SearchCommand();
        }
        #endregion

        #region Function 
        private void LoadStatus() {
            IsBusy = true;
            try {
                ObservableCollection<Option> _statusList = new ObservableCollection<Option>();
                _statusList.Add(new Option { Title = string.Empty, Key = " " });
                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "COMMON_STATUS").ToList())
                        _statusList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                StatusLst = _statusList;

                AccountCategory = Helper.Utils.GetRollsMaryLookupList("ACCT_AGENTTYPE");
                AccountType = Helper.Utils.GetRollsMaryLookupList("AGENT_ACCT_TYPE");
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
                GetAccountRelationshipAnalysisRt _rt = new GetAccountRelationshipAnalysisRt() {
                    bPageNum = __UcPagerVM.PageNum,
                    bPageSize = __UcPagerVM.PageSize,
                };

                if (!string.IsNullOrWhiteSpace(__spvm.UcList4VM.Key))
                    _rt.pStatus = Convert.ToChar(__spvm.UcList4VM.Key);

                _rt.pAccount = Convert.ToString(string.IsNullOrEmpty(__spvm.UcAgentCodeVM.wAgentCodeIn) ? "" : __spvm.UcAgentCodeVM.wAgentCodeIn);
                if (!string.IsNullOrEmpty(__spvm.wText1)) {
                    _rt.pAccountId = __spvm.wText1;
                }
                if (!string.IsNullOrEmpty(__spvm.wText2)) {
                    _rt.pAgentCode_Old = __spvm.wText2;
                }

                if (__spvm.UcDateVM.wDate.HasValue)
                    _rt.pAccountCreatedDate = __spvm.UcDateVM.wDate;

                int _level = 0;
                int.TryParse(__spvm.UcList1VM.Key, out _level);
                _rt.pLevel = _level;

                _rt.pAccountType = string.IsNullOrEmpty(__spvm.UcList2VM.Key) ? "" : __spvm.UcList2VM.Key;
                _rt.pAccountCategory = string.IsNullOrEmpty(__spvm.UcList3VM.Key) ? "" : __spvm.UcList3VM.Key;

                int _accountLocation = 0;
                int.TryParse(__spvm.wText3, out _accountLocation);
                _rt.pCreatedAccountLocation = _accountLocation;

                if (!string.IsNullOrEmpty(__spvm.wText4)) {
                    _rt.pUplineAgent = __spvm.wText4;
                }

                GetAccountRelationshipAnalysisRp _u = await __repository.GetAccountRelationshipAnalysisAsync(_rt);

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetAccountRelationshipAnalysisResult[] _lst = _u.wLst;
                        string _sort = __UcPagerVM.SortParam ?? "";

                        AccountRelationshipAnalysisResult = new ObservableCollection<GetAccountRelationshipAnalysisResult>(_lst);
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
        #endregion
    }
}
