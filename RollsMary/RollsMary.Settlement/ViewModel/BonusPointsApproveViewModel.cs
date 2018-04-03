using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.Settlement.ViewModel {
    public class BonusPointsApproveViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BonusPointsApproveViewModel>(TypeKey);
        }

        #region private properties
        private ISettlementRepository _repository;
        private string _yearMth;
        private List<GetBonusPointsLogResult> __dataLst = new List<GetBonusPointsLogResult>();
        #endregion

        #region Constructor
        public BonusPointsApproveViewModel(ISettlementRepository repository) {
            _repository = repository;
        }
        #endregion

        #region Override

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.BONUSPOINTSAPPROVE;
            //@@ModuleTitle = Lang.typeBONUSPOINTSAPPROVE_Core;
            SetDtlTitleName(Lang.typeBONUSPOINTSAPPROVE_Core);
            base.Set_ViewModel();
        }

        public override void Preload() {
            base.Preload();
            _yearMth = (string)ParamIn.bData;
            LoadData();
        }

        public override void Run_SaveCommand() {
            base.Run_SaveCommand();
            SaveData();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetBonusPointsLogResult>(pListView);
        //}

        #endregion override

        #region properties

        private int _wRecord;
        public int wRecord {
            get { return _wRecord; }
            set {
                Set(() => wRecord, ref _wRecord, value);
            }
        }

        private ObservableCollection<GetBonusPointsLogResult> _BonusPointsLogApproveLst;
        public ObservableCollection<GetBonusPointsLogResult> BonusPointsLogApproveLst {
            get { return _BonusPointsLogApproveLst; }
            set { Set(() => BonusPointsLogApproveLst, ref _BonusPointsLogApproveLst, value); }
        }

        #endregion properties

        #region function

        private async void LoadData() {
            try {
                IsBusy = true;
                var rt = new GetBonusPointsLogRt() {
                    pIsApprove = true,
                    pStatusA = "",
                    pYearMth = _yearMth,
                    pLineGrp = LoginInfo.wLineGrp//2017-05-16 R#30577 加上wLineGrp處理
                };

                var rp = await _repository.GetBonusPointsLog(rt);
                if (SysInfo.IsOK(rp.msg)) {
                    BonusPointsLogApproveLst = new ObservableCollection<GetBonusPointsLogResult>(rp.wLst);
                    if (BonusPointsLogApproveLst.Count == 0) {
                        Set_CommandEnable(CommandLst.SaveCommand, false);
                    }
                   
                    wRecord = rp.wLst.Length;
                } else {
                    if (BonusPointsLogApproveLst != null && BonusPointsLogApproveLst.Count > 0) BonusPointsLogApproveLst.Clear();
                    ShowMessage(DialogType.Error, rp.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private async void SaveData() {

            var submitLst = BonusPointsLogApproveLst.Where(q => q.wStatusA == "N").ToList();
            submitLst.ForEach(q => {
                q.wApproveBy = UpdateUserRid;
                q.wApproveDt = DateTime.UtcNow.AddHours(8);
                q.wUpdBy = UpdateUserRid;
                q.wUpdDt = DateTime.UtcNow.AddHours(8);
                q.wStatusA = "A";
            });
            try {
                IsBusy = true;

                var rt = new SetBonusPointsLogRt() {
                    wLst = submitLst.ToArray(),

                    bActionType = 'U',
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bNonceToken = string.Empty
                };
                var rp = await _repository.SetBonusPointsLog(rt);
                if (SysInfo.IsOK(rp.msg)) {
                    var smsLst = submitLst.Where(q => q.wStatus == 'C' && q.wSMSStatus == 'N').ToList();
                    if (SysInfo.GetLoginInfoCtrlParam("IS_ENABLE_SMS_MULTLANG") == "Y") {
                        SendSms(smsLst);
                    }
                } else {
                    ShowMessage(DialogType.Error, rp.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private async void SendSms(List<GetBonusPointsLogResult> smsLst) {

            // 发送sms成功的集合
            List<GetBonusPointsLogResult> smsSuccLst = new List<GetBonusPointsLogResult>();
            foreach (var e in smsLst) {
                // 發送sms
                // 開始發送...
                // 还没完成发送的代码



                // 发送成功之后，修改状态
                e.wSMSStatus = 'Y';
                smsSuccLst.Add(e);
            };
            // 讲发送sms成功的记录保存
            if (smsSuccLst.Count > 0) {
                var rt = new SetBonusPointsLogRt() {
                    bActionType = 'U',
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bNonceToken = string.Empty
                };
                rt.wLst = smsSuccLst.ToArray();
                var rp = await _repository.SetBonusPointsLog(rt);
            }
            Run_CloseCommand();
        }

        #endregion function
    }
}
