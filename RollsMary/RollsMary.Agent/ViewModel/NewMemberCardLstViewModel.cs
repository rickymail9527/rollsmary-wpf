using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Model;
using RollsMary.Agent.Service;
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

namespace RollsMary.Agent.ViewModel {
    /// <summary>
    /// 會員白卡列表
    /// </summary>
    public class NewMemberCardLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            if (_spvm != null) {
                _spvm.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<NewMemberCardLstViewModel>(TypeKey);
        }

        #region private properties
        private IAgentRepository _repository;
        #endregion

        #region Param Set
        private string _sAgentCodeIn;
        private GetAgent_ByKeyResult _resultSet = new GetAgent_ByKeyResult();
        #endregion

        #region Constructor
        public NewMemberCardLstViewModel(IAgentRepository repository) {
            _repository = repository;
        }
        #endregion

        #region getters and setters
        private ObservableCollection<Rec> _EmptyCardLstResult;

        public ObservableCollection<Rec> EmptyCardLstResult {
            get { return _EmptyCardLstResult; }
            set { Set(() => EmptyCardLstResult, ref _EmptyCardLstResult, value); }
        }

        private string _SelectedLocationGrp;
        public string SelectedLocationGrp {
            get { return _SelectedLocationGrp; }
            set {
                Set(() => SelectedLocationGrp, ref _SelectedLocationGrp, value);
                _UcPagerVM.PageNum = 1;
            }
        }

        private string _AcctType = "";
        public string AcctType {
            get { return _AcctType; }
            set {
                Set(() => AcctType, ref _AcctType, value);
                LoadData();
            }
        }

        private string _CardType = "";
        public string CardType {
            get { return _CardType; }
            set { Set(() => CardType, ref _CardType, value); }
        }
        private string _CName_Last = "";
        public string CName_Last {
            get { return _CName_Last; }
            set { Set(() => CName_Last, ref _CName_Last, value); }
        }

        private string _CName = "";
        public string CName {
            get { return _CName; }
            set { Set(() => CName, ref _CName, value); }
        }
        private string _EName_Last = "";
        public string EName_Last {
            get { return _EName_Last; }
            set { Set(() => EName_Last, ref _EName_Last, value); }
        }

        private string _EName = "";
        public string EName {
            get { return _EName; }
            set { Set(() => EName, ref _EName, value); }
        }

        private DateTime? _BirthDay;
        public DateTime? BirthDay {
            get { return _BirthDay; }
            set { Set(() => BirthDay, ref _BirthDay, value); }
        }
        private string _TelCountryCode = "";
        public string TelCountryCode {
            get { return _TelCountryCode; }
            set { Set(() => TelCountryCode, ref _TelCountryCode, value); }
        }

        private string _TelNo = "";
        public string TelNo {
            get { return _TelNo; }
            set { Set(() => TelNo, ref _TelNo, value); }
        }

        private string _IDNo = "";
        public string IDNo {
            get { return _IDNo; }
            set { Set(() => IDNo, ref _IDNo, value); }
        }
        private string _ConsumptonMethod = "";
        public string ConsumptonMethod {
            get { return _ConsumptonMethod; }
            set { Set(() => ConsumptonMethod, ref _ConsumptonMethod, value); }
        }
        private string _IsSMSSend = "";
        public string IsSMSSend {
            get { return _IsSMSSend; }
            set { Set(() => IsSMSSend, ref _IsSMSSend, value); }
        }
        private string _IsActive = "";
        public string IsActive {
            get { return _IsActive; }
            set { Set(() => IsActive, ref _IsActive, value); }
        }

        private string _CardNo = "";
        public string CardNo {
            get { return _CardNo; }
            set { Set(() => CardNo, ref _CardNo, value); }
        }


        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 1, pText_Text = Lang.wMemberCardNo, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    SetInitSearchPanel();
                }
                return _spvm;
            }
        }

        private UcPagerViewModel _UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }
        private decimal _CreditAmt;
        public decimal CreditAmt {
            get { return _CreditAmt; }
            set { Set(() => CreditAmt, ref _CreditAmt, value); }
        }
        #endregion

        #region Command
        //Grid Command
        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return _editGrid;
            }
        }

        private ICommand _selectionChangedCommand;
        public ICommand SelectionChangedCommand {
            get {
                if (_selectionChangedCommand == null) {
                    _selectionChangedCommand = new RelayCommand<object>((pRecord) => OnSelectionChangedCommand(pRecord));
                }
                return _selectionChangedCommand;
            }
        }

        private void OnSelectionChangedCommand(object pRecord) {
            if (pRecord is Rec) {
                CardNo = ((Rec)pRecord).wCardNo.ToString();

            }
        }

        //Command Function
        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.NEWMEMBERCARDLST;
            ModuleTitle = Lang.txtMemberCardLst;
            TitleName = Lang.txtMemberCardLst;
            base.Set_ViewModel();
        }
        public override void Preload() {
            if (ParamIn != null) {
                if (ParamIn is PopupEmptyMemberCardListModel) {
                    _sAgentCodeIn = ParamIn.bAgentCodeIn;
                    _resultSet = (GetAgent_ByKeyResult)ParamIn.bData;
                }
            }
            Set_CommandEnable(CommandLst.SaveCommand, true);
            // Load Default Values
            AcctType = "0";                             // 0: 太陽城卡  1: Poker King卡
            CardType = "3";                             // 3: 主卡      6: 附屬卡
            CName_Last = "";                            // 中文姓
            CName = _resultSet.wCName;                  // 中文名
            EName_Last = "";                            // 英文姓
            EName = _resultSet.wEName;                  // 英文名
            BirthDay = _resultSet.wBirthDate;           // 生日日期
            IDNo = _resultSet.wIDNo;                    // 證件編號
            ConsumptonMethod = "N";                     // 消費方式 N: 不能消費 S:共用信用額 D: 獨立信用額
            IsSMSSend = "1";                            // 主卡是否接收附屬卡消費訊息  0: 否 1: 是
            IsActive = "0";                             // 是否立即取卡（必填）0: 稍後取卡 1: 立即取卡




            //LoadData();
            base.Preload();
        }
        public override void Run_AddCommand() {
            //  ModelBase _param = new EditAgentMessage() { RowId = -1, bActionType = ActionType.INSERT, pActionType = 'I' };
            //  CreatePageAgentRoveDtl(_param);
            //  base.Run_AddCommand();
        }
        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
                SetInitSearchPanel();
            }
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }
        public override void Run_SearchCommand() {
            //LoadData();
            SearchStr_Org = _spvm.GetSearchStr();
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }
        public override void Run_SaveCommand() {
            // Checking Values 
            if (CardNo == "" || BirthDay == null || TelNo == "" || TelCountryCode == "" || IDNo == "" || CreditAmt < 0) {
                ShowMessage(DialogType.Information, Lang.global_msgMissData);
                return;
            } else if (IsContainDigit(CName_Last) || IsContainDigit(CName) || IsContainDigit(EName_Last) || IsContainDigit(EName)) {
                ShowMessage(DialogType.Information, Lang.txtNameNotAllowNumericOnly);
                return;
            }

            if (MessageBox.Show(Lang.wIsConfirmSelect + " " + CardNo + "?", "", MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                GetBTM_Api_CreateCardRt _rt = new GetBTM_Api_CreateCardRt();
                string _res = string.Empty;
                IsBusy = true;
                _rt.pLineGrp = LoginInfo.wLineGrp;
                _rt.pAgentCodeIn = _resultSet.wAgentCodeIn;
                _rt.pCardNo = CardNo;
                _rt.pAgentCode = _resultSet.wAgentCode;
                _rt.pAgentLevel = _resultSet.wAccountType;
                _rt.pType = AcctType;
                _rt.pCardType = CardType;
                _rt.pLastName = CName_Last;
                _rt.pFirstNname = CName;
                _rt.pEngLastName = EName_Last;
                _rt.pEngFirstName = EName;
                _rt.pBirthday = BirthDay;
                _rt.pTelCountryCode = TelCountryCode;
                _rt.pTelNum = TelNo;
                _rt.pCredit = CreditAmt;
                _rt.pIDNo = IDNo;
                _rt.pConsumptionMethod = "";
                _rt.pSendSMS = IsSMSSend;
                _rt.pCompNo = LoginInfo.wCompNo.ToString();
                _rt.pIsActive = IsActive;

                _res = _repository.GetBTM_Api_CreateCard(_rt);
                if (_res == "OK") {
                    IsBusy = false;
                    ShowMessage(DialogType.Information, Lang.txtBTMCreateCardSuccess);
                    Run_CloseCommand();
                } else {

                    //if (_res.Contains("ERR0008")) {
                    //    IsBusy = false;
                    //    ShowMessage(DialogType.Caution, "本代理不能開多於一張主卡");
                    //    Run_CloseCommand();
                    //} 
                    //else
                    IsBusy = false;
                    ShowMessage(DialogType.Information, _res);
                    return;
                }
                IsBusy = false;
            }

            base.Run_SaveCommand();
        }


        //public override void Run_ListViewExportCommand(object pListView) {
        //    //base.Base_ListViewExport<GetAgentRoveListResult>(pListView);
        //}

        #endregion

        #region private Function
        private void LoadData() {
            try {
                CardNo = "";
                GetBTM_Api_EmptyCardRt _rt = new GetBTM_Api_EmptyCardRt();
                _rt.pLineGrp = LoginInfo.wLineGrp;
                _rt.pMemberCardType = AcctType;
                _rt.pMemberCardLevel = _resultSet.wAccountType;
                GetBTM_Api_EmptyCardRp _c = _repository.GetBTM_Api_EmptyCard(_rt);
                IsBusy = true;
                //_spvm.wText1;                                
                if (_c != null && _c.wData.ResponseCode == "1") {
                    if (_c.wData.CardLst.FirstOrDefault().Rec.Count() > 0) {
                        EmptyCardLstResult = new ObservableCollection<Rec>(_c.wData.CardLst.FirstOrDefault().Rec);
                        //_UcPagerVM.RecordCount = EmptyCardLstResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (EmptyCardLstResult != null) {
                            EmptyCardLstResult.Clear();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                }


            } catch (Exception) {

                throw;

            } finally {
                IsBusy = false;
            }
        }

        private void EditData(object pRecord) {
            //Check_ActionCodeProcess("EDIT", new EditAgentMessage() { RowId = ((GetAgentRoveListResult)pRecord).RowID, pActionType = 'U', bActionType = ActionType.EDIT });
            //Check_ActionCodeProcess("EDIT", new EditAgentMessage() { RowId = ((GetAgentRoveListResult)pRecord).RowID });

        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            // CreatePageAgentRoveDtl(pParam);
        }

        //private void CreatePageAgentRoveDtl(ModelBase pParam) {

        //    CreatePage(typeof(AgentRoveDtlView).Module.Name, typeof(AgentRoveDtlView).FullName, ViewModelCode.AGENTROVEDTL, pParam, pParam.bActionType);

        //}

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadData();
                    }
                    break;
            }
        }

        private void SetInitSearchPanel() {
            // _spvm.UcCompanyVM.wCompNo = 0;
        }
        private static System.Boolean IsNumeric(System.Object Expression) {
            if (Expression == null || Expression is DateTime)
                return false;

            if (Expression is Int16 || Expression is Int32 || Expression is Int64 || Expression is Decimal || Expression is Single || Expression is Double || Expression is Boolean)
                return true;

            try {
                if (Expression is string)
                    Double.Parse(Expression as string);
                else
                    Double.Parse(Expression.ToString());
                return true;
            } catch { } // just dismiss errors but return false
            return false;
        }
        private static System.Boolean IsContainDigit(string pData) {
            if (pData.Any(c => char.IsDigit(c)))
                return true;
            else
                return false;
        }

        #endregion
    }
}
