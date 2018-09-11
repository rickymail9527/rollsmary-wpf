using RollsMary.Rolling.RollingService;
using RollsMary.Rolling.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.Rolling.ViewModel {
    public class ForeignItemViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ForeignItemViewModel>(TypeKey);
        }

        private RollingRepository _repository = new RollingRepository();
        //public ModelBase ParamOut;
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.FOREIGNITEM;
            //@@ModuleTitle = Lang.txtDetail;
            TitleName = Lang.txtDetail;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override void Run_ResetCommand() {
            ForeignTourNo = "";
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            LoadData();
            base.Run_SearchCommand();
        }

        public override void Run_CloseCommand() {
            base.Run_CloseCommand();
        }
        public override void Run_SaveCommand() {
            if (IsPopup) {
                if (ForeignTranDtlList != null && ForeignTranDtlList.Count > 0) {
                    ParamOut = new ModelBase();
                    ParamOut.bData = string.Join(",", ForeignTranDtlList.Where(q => q.wIsSelected).Select(x => x.wRefNo));
                }
                this.PopupClose(true);
            }
            base.Run_SaveCommand();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetForeignTranDtl_RollingResult>(pListView);
        //}

        private string __ForeignTourNo;
        public string ForeignTourNo {
            get { return __ForeignTourNo; }
            set { Set(() => ForeignTourNo, ref __ForeignTourNo, value); }
        }
        private ObservableCollection<GetForeignTranDtl_RollingResult> __ForeignTranDtlList;
        public ObservableCollection<GetForeignTranDtl_RollingResult> ForeignTranDtlList {
            get { return __ForeignTranDtlList; }
            set { Set(() => ForeignTranDtlList, ref __ForeignTranDtlList, value); }
        }

        #region ICommand
        //private ICommand __SearchCommand;
        //public ICommand SearchCommand {
        //    get {
        //        if (__SearchCommand == null) {
        //            __SearchCommand = new RelayCommand(() => LoadData());
        //        }
        //        return __SearchCommand;
        //    }
        //}
        #endregion

        #region Function
        private async void LoadData() {
            GetForeignTranDtl_RollingRt _rt = new GetForeignTranDtl_RollingRt();
            _rt.pAgentCodeIn = ParamIn.bData as string; //UcAgentCodeVM.wAgentCodeIn;
            _rt.pLocation = LoginInfo.wLocation;
            _rt.pForeignTourNo = ForeignTourNo;
            var _rp = await _repository.GetForeignTranDtl_Rolling(_rt);
            if (_rp.msg == "OK") {
                if (_rp.wRecordCount > 0) {
                    ForeignTranDtlList = new ObservableCollection<GetForeignTranDtl_RollingResult>(_rp.wLst);
                } else {
                    ShowMessage(DialogType.Information, Lang.txtMsgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Information, _rp.msg);
            }
        }
        #endregion
    }
}
