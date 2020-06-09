using CRM.Master.MasterService;
using CRM.Master.Service;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Input;

namespace CRM.Master.ViewModel {
    public class RoomAllotmentStrCounterDtlViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RoomAllotmentStrCounterDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region PRIVATE FIELDS
        private IMasterRepository __repository;
        #endregion

        #region PROPERTY
        private ObservableCollection<GetServiceCounterLstResult> __selectedStrCounterLst;
        public ObservableCollection<GetServiceCounterLstResult> SelectedStrCounterLst {
            get { return __selectedStrCounterLst; }
            set { Set(() => SelectedStrCounterLst, ref __selectedStrCounterLst, value); }
        }

        private ObservableCollection<GetServiceCounterLstResult> __strCounterLst;
        public ObservableCollection<GetServiceCounterLstResult> StrCounterLst {
            get { return __strCounterLst; }
            set { Set(() => StrCounterLst, ref __strCounterLst, value); }
        }
        #endregion

        #region CONSTRUCTOR
        public RoomAllotmentStrCounterDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROOMALLOTMENTSERVICECOUNTERDTL;
            ModuleTitle = "ROOMALLOTMENTSERVICECOUNTERDTL";
            TitleName = Lang.typeROOMALLOTMENTSERVICECOUNTERDTL_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            StrCounterLst = new ObservableCollection<GetServiceCounterLstResult>();
            SelectedStrCounterLst = new ObservableCollection<GetServiceCounterLstResult>();

            OnLoaded();
        }

        private async void OnLoaded() {
            IsBusy = true;

            try {
                var _rt = new GetServiceCounterLstRt() {
                    pStatus = 'A',
                    bPageNum = 1,
                    bPageSize = int.MaxValue,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = await Task.Run(() => __repository.GetServiceCounterLst(_rt));
                if (_rp?.msg == "OK") {
                    var _existCounter = ParamIn.bData as ObservableCollection<SetServiceCounterAllotmentResult>;

                    StrCounterLst.AddRange(_rp.wLst?.Where(item => _existCounter?.Any(x => x.wCounterRid == item.RowID) != true));
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            } finally {
                IsBusy = false;
            }
        }
        #endregion

        #region COMMAND
        private ICommand __selectedCommand;
        public ICommand SelectedCommand {
            get { return __selectedCommand ?? (__selectedCommand = new RelayCommand<GetServiceCounterLstResult>(SelectedData)); }
        }

        private void SelectedData(GetServiceCounterLstResult result) {
            if (SelectedStrCounterLst.Contains(result) == false) {
                SelectedStrCounterLst.Add(result);
            } else if (SelectedStrCounterLst.Contains(result) == true) {
                SelectedStrCounterLst.Remove(result);
            }
        }

        private ICommand __okCommand;
        public ICommand OKCommand {
            get { return __okCommand ?? (__okCommand = new RelayCommand<object>(OkCommandFunc)); }
        }

        private void OkCommandFunc(object pRecord) {
            ParamIn.bData = SetStrCounterAllotment();
            ParamOut = ParamIn;

            Run_CloseCommand(true);
        }

        private ICommand __cancelCommand;
        public ICommand CancelCommand {
            get { return __cancelCommand ?? (__cancelCommand = new RelayCommand(Run_CloseCommand)); }
        }
        #endregion

        private List<SetServiceCounterAllotmentResult> SetStrCounterAllotment() {
            var _lst = new List<SetServiceCounterAllotmentResult>();

            _lst.AddRange(SelectedStrCounterLst?.Select(item => new SetServiceCounterAllotmentResult {
                wName = item.wName,
                wCode = item.wCode,
                wCounterRid = item.RowID,
                wCurrCode = item.wCurrCode,
                wCrtBy = item.wCrtBy,
                wCrtDt = item.wCrtDt,
                wUpdBy = item.wUpdBy,
                wUpdDt = item.wUpdDt,
                wDefaultHotelCode = item.wDefaultHotelCode,
                wRegion = item.wRegion,
                wRemark = item.wRemark,
                wRollexCompNo = item.wRollexCompNo,
                wSeqNo = item.wSeqNo,
                wSmsRoomID = item.wSmsRoomID ?? 0,
                wStatus = item.wStatus
            }));

            return _lst;
        }
    }
}