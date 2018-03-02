using CRM.Master.MasterService;
using CRM.Master.Service;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace CRM.Master.ViewModel {
    /// <summary>
    /// CRM > 基本管理 > 證件簽發地管理
    /// </summary>
    public class RoomAllotmentStrCounterDtlViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RoomAllotmentStrCounterDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #region private properties
        private IMasterRepository __repository;
        #endregion private properties

        private List<SetServiceCounterAllotmentResult> __strCounterAllotmentLst;
        public List<SetServiceCounterAllotmentResult> StrCounterAllotmentLst {
            get { return __strCounterAllotmentLst; }
            set {
                Set(() => StrCounterAllotmentLst, ref __strCounterAllotmentLst, value);
                RaisePropertyChanged("StrCounterAllotmentLst");
            }
        }

        public RoomAllotmentStrCounterDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
            StrCounterLst = new ObservableCollection<GetServiceCounterResult>();
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROOMALLOTMENTSERVICECOUNTERDTL;
            ModuleTitle = "ROOMALLOTMENTSERVICECOUNTERDTL";
            TitleName = Lang.typeROOMALLOTMENTSERVICECOUNTERDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            StrCounterAllotmentLst = new List<SetServiceCounterAllotmentResult>();
            LoadData();
            base.Preload();
        }

        private List<GetServiceCounterResult> __strCounterLstData;
        public List<GetServiceCounterResult> StrCounterLstData {
            get { return __strCounterLstData; }
            set { Set(() => StrCounterLstData, ref __strCounterLstData, value); }
        }

        private ObservableCollection<GetServiceCounterResult> __strCounterLst;
        public ObservableCollection<GetServiceCounterResult> StrCounterLst {
            get { return __strCounterLst; }
            set { Set(() => StrCounterLst, ref __strCounterLst, value); }
        }


        private ICommand _isSelect;
        public ICommand IsSelect {
            get {
                if (_isSelect == null) {
                    _isSelect = new RelayCommand<object>((param) => SelectedData(param));
                }
                return _isSelect;
            }

        }

        private void SelectedData(object pRecord) {
            ModelBase _param = new ModelBase();
            _param.bData = pRecord;
            ParamOut = _param;

            GetServiceCounterResult result = (GetServiceCounterResult)pRecord;
            if (StrCounterLst.Contains(result) == false) {
                StrCounterLst.Add(result);
            } else if (StrCounterLst.Contains(result) == true) {
                StrCounterLst.Remove(result);
            }
        }

        private ICommand _okCommand;
        public ICommand OkCommand {
            get {
                if (_okCommand == null) {
                    _okCommand = new RelayCommand<object>((param) => OkCommandFunc(param));
                }
                return _okCommand;
            }

        }

        private void OkCommandFunc(object pRecord) {
            SetStrCounterAllotmentObject();
            ParamIn.bData = StrCounterAllotmentLst;
            ParamOut = ParamIn;
            Run_CloseCommand(true);
        }

        private ICommand _cancelCommand;
        public ICommand CancelCommand {
            get {
                if (_cancelCommand == null) {
                    _cancelCommand = new RelayCommand<object>((param) => CancelCommandFunc());
                }
                return _cancelCommand;
            }

        }

        private void CancelCommandFunc() {
            Run_CloseCommand();
        }

        #region function
        private void LoadData() {
            IsBusy = true;
            try {
                GetServiceCounterRt _rt = new GetServiceCounterRt() {
                    pStatus = 'A',
                    bPageNum = 1,
                    bPageSize = 999,
                    bIp = LoginInfo.wCurrentIp
                };
                GetServiceCounterRp _u = __repository.GetServiceCounter(_rt);
                if (_u.msg == "OK" && _u.wRecordCount > 0) {
                    ObservableCollection<SetServiceCounterAllotmentResult> temp = ParamIn.bData as ObservableCollection<SetServiceCounterAllotmentResult>;
                    StrCounterLstData = new List<GetServiceCounterResult>();
                    foreach (var item in _u.wLst) {
                        if ((temp == null) || ((temp != null) && (!(temp.Any(t => t.wCounterRid == item.RowID))))) {
                            StrCounterLstData.Add(item);
                        }
                    }

                    //StrCounterLstData = _u.wLst.ToList();                    
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void SetStrCounterAllotmentObject() {
            if (StrCounterLst != null && StrCounterLst.Count > 0) {
                SetServiceCounterAllotmentResult result;
                foreach (GetServiceCounterResult item in StrCounterLst) {
                    result = new SetServiceCounterAllotmentResult();
                    result.wName = item.wName;
                    result.wCode = item.wCode;
                    result.wCounterRid = item.RowID;
                    result.wCurrCode = item.wCurrCode;
                    result.wCrtBy = item.wCrtBy;
                    result.wCrtDt = item.wCrtDt;
                    result.wUpdBy = item.wUpdBy;
                    result.wUpdDt = item.wUpdDt;
                    result.wDefaultHotelCode = item.wDefaultHotelCode;
                    result.wRegion = item.wRegion;
                    result.wRemark = item.wRemark;
                    if (item.wRollexCompNo != null)
                        result.wRollexCompNo = (int)item.wRollexCompNo;
                    result.wSeqNo = item.wSeqNo;
                    if (item.wSmsRoomID != null)
                        result.wSmsRoomID = (int)item.wSmsRoomID;
                    result.wStatus = item.wStatus;
                    StrCounterAllotmentLst.Add(result);
                }
            }
        }
        #endregion
    }
}