using CRM.Other.OtherService;
using CRM.Other.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;

namespace CRM.Other.ViewModel {
    public class AdviceFollowDtlViewModel : ViewModelBase {
        private IOtherRepository __repository;

        #region CLEANUP
        public override void Cleanup() {
            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ComplaintFollowDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region PROPERTY
        private GetAdviceFollowResult __adviceFollowResult;
        public GetAdviceFollowResult AdviceFollowResult {
            get { return __adviceFollowResult; }
            set { this.Set(() => AdviceFollowResult, ref __adviceFollowResult, value); }
        }

        private UcUserViewModel __followUserVM;
        public UcUserViewModel FollowUserVM {
            get {
                if (__followUserVM == null) {
                    __followUserVM = new UcUserViewModel();
                    __followUserVM.PropertyChanged += FollowUserVM_PropertyChanged;
                }
                return __followUserVM;
            }
        }

        private UcDateViewModel __ucDateTranDateTime;
        public UcDateViewModel UcDateTranDateTime {
            get {
                return __ucDateTranDateTime ?? (__ucDateTranDateTime = new UcDateViewModel {
                    IsShowYear = false,
                    IsShowYearMth = false,
                    IsShowDateText = false,
                    IsShowDate = true,
                    IsShowTime = true
                });
            }
            set { UcDateTranDateTime = value; }
        }

        private ReadOnlyObservableCollection<Option> __deptLst;
        public ReadOnlyObservableCollection<Option> DeptLst {
            get { return __deptLst; }
            set { Set(() => DeptLst, ref __deptLst, value); }
        }

        private ReadOnlyObservableCollection<Option> __statusLst;
        public ReadOnlyObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }
        #endregion

        #region CONSTRUCTOR
        public AdviceFollowDtlViewModel(IOtherRepository pRepository) {
            this.__repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ADVICEFOLLOWDTL;
            ModuleTitle = "ADVICEFOLLOWDTL";
            TitleName = Lang.typeADVICEFOLLOWDTL_Core;

            base.Set_ViewModel();
        }

        public override async void Preload() {
            this.IsBusy = true;

            this.LoadDepartment();
            this.LoadStatus();

            AdviceFollowResult = new GetAdviceFollowResult {
                RowID = 0,
                wAdviceRID = ParamIn.bRowID,
                wFollowBy = 0,
                wFollowDeptCd = string.Empty,
                wContent = string.Empty,
                RecordState = "I",
                wStatus = 'A'
            };

            if (ParamIn.bActionType == ActionType.UPDATE) {
                await this.LoadAdviceFollow(ParamIn.bRowID);
            } else {
                UcDateTranDateTime.wDate = DateTime.UtcNow.AddHours(8);
                UcDateTranDateTime.wTime = DateTime.UtcNow.AddHours(8);
                FollowUserVM.SetUsrData(0);
            }

            this.IsBusy = false;

            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (UcDateTranDateTime.wDateTime == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wFollowDateTime)));
                return false;
            }

            if (FollowUserVM.UsrData == null || FollowUserVM.UsrData.RowID == 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wFollowBy)));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public async override void Run_SaveCommand() {
            if (!this.IsBusy) {
                var hasError = await this.SaveResult(base.UpdateUserRid.GetValueOrDefault(0));
                if (!hasError) {
                    Run_CloseCommand();
                    base.Run_SaveCommand();
                }
            }
        }
        #endregion

        private async Task<bool> SaveResult(long pUpdBy) {
            var hasError = true;

            if (!this.IsBusy) {
                try {
                    // 如果沒有經手人，拋出異常
                    if (pUpdBy <= 0)
                        throw new ArgumentException(Lang.global_msgMissActionCode);

                    this.IsBusy = true;

                    AdviceFollowResult.wFollowDt = UcDateTranDateTime.wDateTime.Value.ToString("yyyy-MM-dd HH:mm:ss");
                    AdviceFollowResult.wFollowBy = FollowUserVM.UsrData.RowID;
                    AdviceFollowResult.wUpdBy = (long)LoginInfo.wUserRid;

                    var _rt = new SetAdviceFollowRt {
                        pLst = new[] { AdviceFollowResult },
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };

                    var _rp = await Task.Run(() => __repository.SetAdviceFollow(_rt));
                    if (_rp?.msg != "OK") {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Advice Follow Details", ParamIn.bActionType.ToString(), _rp.msg));
                    } else {
                        hasError = false;

                        if (_rp?.wLst?.Length > 0) {
                            AdviceFollowResult.RowID = _rp.wLst[0].RowID;
                        }

                        ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Advice Follow Details", ParamIn.bActionType.ToString(), e.Message));
                } finally {
                    this.IsBusy = false;
                }
            }

            return hasError;
        }

        private async Task LoadAdviceFollow(long pRowID) {
            try {
                var _rt = new GetAdviceFollowRt() {
                    pRowID = pRowID,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = await Task.Run(() => __repository.GetAdviceFollow(_rt));
                if (_rp?.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        AdviceFollowResult = _rp.wLst[0];

                        UcDateTranDateTime.IsEnable = false;
                        UcDateTranDateTime.wDate = DateTime.Parse(AdviceFollowResult.wFollowDt);
                        UcDateTranDateTime.wTime = DateTime.Parse(AdviceFollowResult.wFollowDt);

                        FollowUserVM.SetUsrData(AdviceFollowResult.wFollowBy);
                    }
                } else {
                    if (_rp != null)
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private void LoadDepartment() {
            this.DeptLst = new ReadOnlyObservableCollection<Option>(new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept));
        }

        private void LoadStatus() {
            var _lst = new ObservableCollection<Option>();
            _lst.AddRange(SysInfo.mCRMDBLookup.Where(item => item.wType == "COMMON_STATUS").Select(item => new Option { Title = item.wTitle, Key = item.wCode }));

            this.StatusLst = new ReadOnlyObservableCollection<Option>(_lst);
        }

        private void FollowUserVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wDeptCd") {
                AdviceFollowResult.wFollowDeptCd = DeptLst?.FirstOrDefault(item => item.Key == FollowUserVM.wDeptCd)?.Key ?? string.Empty;
            }
        }
    }
}
