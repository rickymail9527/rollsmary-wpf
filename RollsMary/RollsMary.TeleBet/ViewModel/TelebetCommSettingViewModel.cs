using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.TeleBet.Service;
using RollsMary.TeleBet.TelebetService;

namespace RollsMary.TeleBet.ViewModel {
    public class TelebetCommSettingViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TelebetCommSettingViewModel>(TypeKey);
        }

        private List<Option> _CompanyOptionLst = new List<Option>();
        private ITelebetRepository __repository;

        public TelebetCommSettingViewModel(ITelebetRepository pRepository) { __repository = pRepository; }

        public override void Set_ViewModel() {

            FunctionCd = ViewModelCode.TELEBETCOMMSETTING;
            ModuleTitle = Lang.typeTELEBETCOMMSETTING_Core;
            TitleName = Lang.typeTELEBETCOMMSETTING_Core;

            base.Set_ViewModel();
        }

        private void LoadCompanyOptionLst() {
            try {
                IsBusy = true;

                GetTelebetCompSetOptLstRp _u = __repository.GetTelebetCompSetOptLst(new OnlyBaseRt() { });

                if (_u.wRecordCount > 0) {

                    _CompanyOptionLst = (from o in _u.wLst
                                         select new Option {
                                             Key = o.CompNo.ToString(),
                                             wDescr = o.Location,
                                             //       Title = "(" + o.wCageCName + " Room " + o.wRoomCName + ") " + o.wTableCName
                                             Title = o.CompCName
                                         }).ToList();

                    //     SearchPanelVM.UcList1VM.ItemList = _CompanyOptionLst;
                }
            } finally {
                IsBusy = false;
            }
        }

        public override void Preload() {


            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);

            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override void Run_ListViewExportCommand(object pListView) {
            base.Base_ListViewExport<GetTelebetCommSetResult>(pListView);
        }

        #region UC

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    LoadCompanyOptionLst();

                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();


                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList1,
                        pSeq = 1,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pUcList_ItemList = _CompanyOptionLst,
                        pUcList_ItemListName = Lang.txtCompany
                    });

                    //  _spvm.UcList1VM.PropertyChanged += UcLocation_PropertyChanged;
                    /*
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Company,
                        pSeq = 1,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pCompIsShowCurrCode = false,
                        pCompIsShowLocation = false,
                        pCompIsShowAllCompany = false,
                    });
                    _spvm.UcCompanyVM.wLocation = "philippines";
                    */

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Date, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pDateIsShowYearMth = true, pDateIsShowDate = false, pDate_YearMthText = Lang.txtYearMth });
                }
                return _spvm;
            }
        }

        #endregion

        #region Command


        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {

            Load_Data();

            base.Run_SearchCommand();
        }

        public override void Run_ResetCommand() {
            _spvm.Reset();
            Run_Base_Command(CommandLst.SearchCommand);

            base.Run_ResetCommand();
        }

        public override void Run_AddCommand() {

            Insert_Data();

            base.Run_AddCommand();
        }

        public override bool Before_SaveCommand() {

            if (TelebetCommSetData.GetChange().Count == 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgNoChange);
                return false;
            }
            return base.Before_SaveCommand();
        }


        public override void Run_SaveCommand() {

            Save_Data();

            base.Run_SaveCommand();
        }

        private ICommand __DelCommand;

        public ICommand DelCommand {
            get {
                if (__DelCommand == null) {
                    __DelCommand = new RelayCommand<object>((param) => Del_Data((GetTelebetCommSetResult)param));
                }
                return __DelCommand;
            }
        }

        #endregion

        #region Data Binding

        private List<Option> _RatioLst;
        public List<Option> RatioLst {

            get { return _RatioLst; }
            set {
                Set(() => RatioLst, ref _RatioLst, value);

            }
        }

        public List<Option> CurrCodeLst {
            get {
                List<Option> _lst = new List<Option>();


                if (LoginInfo.wLocation == "philippines") {
                    _lst = Share.Global.OptionLst.TelebetRatioOptLst.CurrCodeOptionsForPHL;
                } else {
                    _lst = Share.Global.OptionLst.TelebetRatioOptLst.CurrCodeOptionsForVNM;
                }

                return _lst;

            }
        }




        private void Del_Data(GetTelebetCommSetResult pItem) {
            TelebetCommSetData.Remove(pItem);
        }

        private DataList<GetTelebetCommSetResult> __TelebetCommSetData = null;

        public DataList<GetTelebetCommSetResult> TelebetCommSetData { get { return __TelebetCommSetData; } set { Set(() => TelebetCommSetData, ref __TelebetCommSetData, value); } }

        private string __HideColumns = "30";

        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }

        #endregion

        #region Function

        private async void Load_Data() {
            try {
                IsBusy = true;
                bool _IsAllSelectRollModeComp = SysInfo.IsAllSelectRollModeComp(Int32.Parse(SearchPanelVM.UcList1VM.Key));

                HideColumns = _IsAllSelectRollModeComp ? "" : "4,6,7";

                GetTelebetCommSetRp _u = await __repository.GetTelebetCommSetAsync(new GetTelebetCommSetRt() { pCompNo = Int32.Parse(SearchPanelVM.UcList1VM.Key), pYearMth = SearchPanelVM.UcDateVM.wYearMth });

                if (_u.wRecordCount > 0) {
                    TelebetCommSetData = new DataList<GetTelebetCommSetResult>(_u.wLst.OrderBy(o => o.CapitalType)
                        .ThenBy(o => o.CurrCode)
                        .ThenBy(o => o.AgentRatio)
                        );

                    if (SearchPanelVM != null)
                        SearchPanelVM.ShowShortSearchPanel();
                } else {
                    TelebetCommSetData = new DataList<GetTelebetCommSetResult>();
                }

                Set_CommandEnable(CommandLst.AddCommand, true, false);
                Set_CommandEnable(CommandLst.SaveCommand, true, false);
            } finally {
                IsBusy = false;
            }
        }

        private void Insert_Data() {

            TelebetCommSetData.Insert(0, new GetTelebetCommSetResult() {
                CompNo = Int32.Parse(_spvm.UcList1VM.Key),//.wCompNo,
                Location = _spvm.UcList1VM.SelectedItem.wDescr,
                YearMth = _spvm.UcDateVM.wYearMth,
                CapitalType = "C",
                UpdDt = DateTime.UtcNow.AddHours(8),
                EffectDt = DateTime.UtcNow.AddHours(8),
            });

        }


        private async void Save_Data() {
            try {
                IsBusy = true;
                DataList<GetTelebetCommSetResult> UpdateData = TelebetCommSetData.GetChange();
                foreach (var item in UpdateData) {
                    item.UpdBy = UpdateUserRid ?? 0;
                }
                SetTelebetCommSetRp _u = await __repository.SetTelebetCommSetAsync(new SetTelebetCommSetRt() { bMainCompNo = LoginInfo.wCompMainNo, pLst = UpdateData.ToArray() });

                if (_u.ErrCode == 0) {
                    Load_Data();
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + _u.msg);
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
