using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;

using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Base.Model;
using RollsMary.Share.Global;
using RollsMary.Share.Helper;
using RollsMary.Share.Resources;
using RollsMary.Master.View;
using RollsMary.Master.Model;
using RollsMary.Master.Service;
using RollsMary.Master.MasterService;

using System.Collections.ObjectModel;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;
using RollsMary.Share.Global.Constants;
using System.Windows;

namespace RollsMary.Master.ViewModel {
    public class CounterRollingViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        private MasterRepository _repository = new MasterRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.COUNTERROLLING;
            ModuleTitle = "Rolling Tran Lst";

            base.TitleName = Lang.typeCOUNTERROLLING_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        private ObservableCollection<GetCounterRollingRollTranResult> _RollingTranData;
        private ObservableCollection<GetRollTranDtlByTranNoResult> _RollingTranDtlData;
        public ObservableCollection<GetCounterRollingRollTranResult> RollingTranData {
            get { return _RollingTranData; }
            set { Set(() => RollingTranData, ref _RollingTranData, value); }
        }

        public ObservableCollection<GetRollTranDtlByTranNoResult> RollingTranDtlData {
            get { return _RollingTranDtlData; }
            set { Set(() => RollingTranDtlData, ref _RollingTranDtlData, value); }
        }

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel();
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Location, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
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

        private UcAgentViewModel _UcAgentVM;

        public UcAgentViewModel UcAgentVM {
            get {
                //Load when using control
                if (_UcAgentVM == null) {
                    _UcAgentVM = new UcAgentViewModel();
                    _UcAgentVM.isUseCardCode = true;
                    _UcAgentVM.PropertyChanged += _UcAgentVM_PropertyChanged;
                }
                return _UcAgentVM;
            }
        }

        private void _UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wAgentCodeIn") {
                _UcAgentRollingInfoVM.wCardCode = _UcAgentVM.wCardCode;
                _UcAgentRollingInfoVM.wAgentCodeIn = _UcAgentVM.wAgentCodeIn;
            }
        }

        private UcAgentRollingInfoViewModel _UcAgentRollingInfoVM;

        public UcAgentRollingInfoViewModel UcAgentRollingInfoVM {
            get {
                if (_UcAgentRollingInfoVM == null) {
                    _UcAgentRollingInfoVM = new UcAgentRollingInfoViewModel();
                    _UcAgentRollingInfoVM.PropertyChanged += _UcAgentRollingInfoVM_PropertyChanged;
                }
                return _UcAgentRollingInfoVM;
            }
        }

        void _UcAgentRollingInfoVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (_UcAgentRollingInfoVM.wRollTranRolling != decimal.Zero) {
                VisAddCapital = Visibility.Collapsed;
                VisSumAmount = Visibility.Visible;
            }
            else {
                VisAddCapital = Visibility.Visible;
                VisSumAmount = Visibility.Collapsed;
            }
        }

        private UcCompanyViewModel _UcCompanyVM;

        public UcCompanyViewModel UcCompanyVM {
            get {
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new UcCompanyViewModel();
                    _UcCompanyVM.IsShowCurrCode = false;
                    _UcCompanyVM.IsShowLocation = false;
                    //_UcCompanyVM.IsShowAllCompany = true;
                    _UcCompanyVM.wCompNo = LoginInfo.wCompNo;
                }
                return _UcCompanyVM;
            }
        }

        private UcDateShiftViewModel _UcDateShiftVM;

        public UcDateShiftViewModel UcDateShiftVM {
            get {
                if (_UcDateShiftVM == null) {
                    _UcDateShiftVM = new UcDateShiftViewModel();
                    _UcDateShiftVM.wShift = LoginInfo.wInputShift;
                    _UcDateShiftVM.wDate = LoginInfo.wInputDate;
                }
                return _UcDateShiftVM;
            }
        }

        private UcCompanyViewModel _UcCompanyCurrVM;

        public UcCompanyViewModel UcCompanyCurrVM {
            get {
                if (_UcCompanyCurrVM == null) {
                    _UcCompanyCurrVM = new UcCompanyViewModel();
                    _UcCompanyCurrVM.IsShowLocation = false;
                    _UcCompanyCurrVM.IsShowCompany = false;
                    _UcCompanyCurrVM.wCompNo = LoginInfo.wCompNo;
                }
                return _UcCompanyCurrVM;
            }
        }

        private string _wOperateRefNo;
        public string wOperateRefNo {
            get { return _wOperateRefNo; }
            set {
                Set(() => wOperateRefNo, ref _wOperateRefNo, value);
            }
        }
        
        private string _wForeignRefNo;
        public string wForeignRefNo {
            get { return _wForeignRefNo; }
            set {
                Set(() => wForeignRefNo, ref _wForeignRefNo, value);
            }
        }

        private string _wBPlayRefNo;
        public string wBPlayRefNo {
            get { return _wBPlayRefNo; }
            set {
                Set(() => wBPlayRefNo, ref _wBPlayRefNo, value);
            }
        }
        //Command Function
        //Just override the command which you use.
        public override void Run_ResetCommand() {
            LoadData();
            base.Run_ResetCommand();
        }
        public override void Run_SearchCommand() {

            LoadData();
            base.Run_SearchCommand();
        }

        //Grid Command
        private ICommand _selectedCapitalGrid;
        public ICommand selectedCapitalGrid {
            get {
                if (_selectedCapitalGrid == null) {
                    _selectedCapitalGrid = new RelayCommand<object>((param) => SelectedCapitalData(param));
                }
                return _selectedCapitalGrid;
            }
        }

        private ICommand _refGrid;
        public ICommand refGrid {
            get {
                if (_refGrid == null) {
                    _refGrid = new RelayCommand<object>((param) => RefData(param));
                }
                return _refGrid;
            }
        }

        private ICommand _doubleClickRollTranGrid;

        public ICommand doubleClickRollTranGrid {
            get {
                if (_doubleClickRollTranGrid == null) {
                    _doubleClickRollTranGrid = new RelayCommand<object>((param) => RollTranListData(param));
                }
                return _doubleClickRollTranGrid;
            }
        }

        private object _selectedRollTran;
        public object selectedRollTran {
            get { return _selectedRollTran; }
            set {
                Set(() => selectedRollTran, ref _selectedRollTran, value);
                RollTranListData(selectedRollTran);
                _UcAgentVM.wCardCode = ((GetCounterRollingRollTranResult)selectedRollTran).wCardCode;
                _UcAgentVM.wAgentCodeIn = ((GetCounterRollingRollTranResult)selectedRollTran).wAgentCodeIn;
                wOperateRefNo = ((GetCounterRollingRollTranResult)selectedRollTran).wOperateRefNo;
                wForeignRefNo = ((GetCounterRollingRollTranResult)selectedRollTran).wForeignRefNo;
                wBPlayRefNo = ((GetCounterRollingRollTranResult)selectedRollTran).wBPlayRefNo;
            }
        }

        private Visibility _VisSumAmount;
        private Visibility _VisAddCapital;

        public Visibility VisSumAmount {
            get { return _VisSumAmount; }
            set { Set(() => VisSumAmount, ref _VisSumAmount, value); }
        }

        public Visibility VisAddCapital {
            get { return _VisAddCapital; }
            set { Set(() => VisAddCapital, ref _VisAddCapital, value); }
        }

        private System.Windows.Controls.Primitives.ToggleButton _setTypeCommand;

        public System.Windows.Controls.Primitives.ToggleButton setTypeCommand {
            get { return _setTypeCommand; }
            set {
                Set(() => setTypeCommand, ref _setTypeCommand, value);
                if (setTypeCommand.IsChecked ?? false) {
                    VisAddCapital = Visibility.Visible;
                    VisSumAmount = Visibility.Collapsed;
                }
                else {
                    VisAddCapital = Visibility.Collapsed;
                    VisSumAmount = Visibility.Visible;
                }
            }
        }
        #region Function

        private async void LoadData() {
            GetRollingTranRt _rt = new GetRollingTranRt() { pCompNo = LoginInfo.wCompNo, pLineGrp = LoginInfo.wLineGrp, pTranNo = "", bPageNum = _UcPagerVM.PageNum, bPageSize = _UcPagerVM.PageSize };
            GetRollingTranRp _u = await _repository.GetRollingTran(_rt);

            if (_u.wRecordCount > 0) {
                RollingTranData = new ObservableCollection<GetCounterRollingRollTranResult>(_u.wLst);
                //_UcPagerVM.RecordCount = CompanyResult.FirstOrDefault().wCageCount ?? 0;
            }
            else {
                _UcPagerVM.RecordCount = 0;
                if (RollingTranData != null)
                    RollingTranData.Clear();

                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
            }
        }

        private async void RollTranListData(object pRecord) {
            GetRollingTranDtlByTranNoRt _rt = new GetRollingTranDtlByTranNoRt() {
                pTranNo = ((GetCounterRollingRollTranResult)pRecord).wTranNo
            };
            GetRollingTranDtlByTranNoRp _u = await _repository.GetRollingTranDtlByTranNo(_rt);

            if (_u.wRecordCount > 0) {
                RollingTranDtlData = new ObservableCollection<GetRollTranDtlByTranNoResult>(_u.wLst);
            }
            else {
                _UcPagerVM.RecordCount = 0;
                if (RollingTranDtlData != null)
                    RollingTranDtlData.Clear();
            }
        }

        private void SelectedCapitalData(object pRecord) {
            CreatePopup(typeof(RollingCapitalLstView), "", new RollingTranModel() { wTranNo =((GetCounterRollingRollTranResult)pRecord).wTranNo }, true);
        }

        private void RefData(object pRecord) {
            CreatePopup(typeof(RollingEditRefNoView), "", new RollingTranModel() {
                wAgentCodeIn = ((GetCounterRollingRollTranResult)pRecord).wAgentCode,
                wTranNo = ((GetCounterRollingRollTranResult)pRecord).wTranNo,
                wAgentCardCodeDisplay = ((GetCounterRollingRollTranResult)pRecord).wAgentCode_Display,
                wOperateRefNo = ((GetCounterRollingRollTranResult)pRecord).wOperateRefNo,
                wForeignRefNo = ((GetCounterRollingRollTranResult)pRecord).wForeignRefNo,
                wBPlayRefNo = ((GetCounterRollingRollTranResult)pRecord).wBPlayRefNo
            }, true);
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            Messenger.Default.Send<FunctionMessage>(new FunctionMessage() {
                pLibraryName = typeof(CompanyDtlView).Module.Name,
                pNamespace = typeof(CompanyDtlView).FullName,
                pMenuFunctionCd = ViewModelCode.COMPANYDTL,
                pParentTypeKey = TypeKey,
                pParam = pParam
            });
            // Popup View
            //CreatePopup(typeof(CompanyDtlView), "COMPANYDTL_RTN", pParam,true);
        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    LoadData();
                    break;
            }
        }
        #endregion

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            _spvm.Cleanup();
            base.Cleanup();
        }
    }
}