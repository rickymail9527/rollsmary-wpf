using GalaSoft.MvvmLight.Command;
using RollsMary.Foreign.ForeignService;
using RollsMary.Foreign.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Foreign.ViewModel.Popup {
    public class PopupForeignTranDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupForeignTranDtlViewModel>(TypeKey);
        }

        #region properties
        private IForeignRepository __repository = new ForeignRepository();

        #endregion

        #region constructor

        public PopupForeignTranDtlViewModel() {
        }
        #endregion constructor

        #region ICommand

        private ICommand __EditCommand;
        public ICommand EditCommand {
            get {
                if (__EditCommand == null) {
                    __EditCommand = new RelayCommand<object>((param) => Edit_Data((GetForeignTranDtlV2Result)param));
                }
                return __EditCommand;
            }
        }
        #endregion

        #region getter and setter        
        private ObservableCollection<GetForeignTranDtlV2Result> _ForeignTranLst;
        public ObservableCollection<GetForeignTranDtlV2Result> ForeignTranLst { get { return _ForeignTranLst; } set { Set(() => ForeignTranLst, ref _ForeignTranLst, value); } }

        private Int32 _wRecordCount = 0;
        public Int32 wRecordCount { get { return _wRecordCount; } set { Set(() => wRecordCount, ref _wRecordCount, value); } }

        #endregion getter and setter

        #region public functions

        public override void Set_ViewModel() {
            //FunctionCd = ViewModelCode.FOREIGNTRANLST;
            ModuleTitle = Lang.txtDetail;
            this.TitleName = Lang.txtDetail;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.ExportCommand, false);
            if (ParamIn != null) {
                LoadForeignTranLst();
            }
            base.Preload();
        }

        public override void Run_ListViewExportCommand(object pListView) {
            base.Base_ListViewExport<GetForeignTranDtlV2Result>(pListView);
        }

        #endregion public functions

        #region private functions

        private async void LoadForeignTranLst() {
            IsBusy = true;
            try {

                GetForeignTranDtlRt _rt = new GetForeignTranDtlRt() {
                    pAgentCodeIn = "",
                    pStartDate = null,
                    pEndDate = null,
                    pRefNo = ParamIn.bRefNo,
                    pSettleDate = null,
                    pStatus = "",
                    pForeignTourNo = "",
                    pIsShowAll = 'Y',
                    pIsTourFinish = "",
                    pGameSite = "",
                    pLineGrp = LoginInfo.wLineGrp,
                    bPageNum = 1,
                    bPageSize = 99999
                };

                GetForeignTranDtlV2Rp _rp = await __repository.GetForeignTranDtlV2Async(_rt);
                if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                    ForeignTranLst = new ObservableCollection<GetForeignTranDtlV2Result>(_rp.wLst.OrderByDescending(x => x.wSeqNo));
                }
            } finally {
                IsBusy = false;
            }

        }

        private void Edit_Data(GetForeignTranDtlV2Result pRecord) {
            if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_FOREIGNV2", "") == "Y") {
                CreatePage(typeof(View.ForeignTranDtlV2View).Module.Name, typeof(View.ForeignTranDtlV2View).FullName, ViewModelCode.FOREIGNTRANDTLV2, new Model.ForeignModel() { bRowID = pRecord.RowID, pTourNo = pRecord.wForeignTourNo, bRefNo = pRecord.wRefNo, pForeignTranRID = pRecord.wForeignTranRID }, ActionType.EDIT);
            } else {
                CreatePage(typeof(View.ForeignTranDtlView).Module.Name, typeof(View.ForeignTranDtlView).FullName, ViewModelCode.FOREIGNTRANDTL, new Model.ForeignModel() { bRowID = pRecord.RowID, pTourNo = pRecord.wForeignTourNo, bRefNo = pRecord.wRefNo, pForeignTranRID = pRecord.wForeignTranRID }, ActionType.EDIT);
            }
            base.PopupClose(false);
        }
        #endregion

    }
}
