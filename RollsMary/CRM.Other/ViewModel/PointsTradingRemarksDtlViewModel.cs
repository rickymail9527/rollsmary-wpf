using CRM.Other.OtherService;
using CRM.Other.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Linq;
using System.Threading.Tasks;

namespace CRM.Other.ViewModel {

    /// <summary>
    /// CRM > 其他  積分買賣管理 >  積分備註
    /// </summary>
    public class PointsTradingRemarksDtlViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PointsTradingRemarksDtlViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IOtherRepository __repository;
        #endregion private properties

        public PointsTradingRemarksDtlViewModel(IOtherRepository pRepository) {
            __repository = pRepository;
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POINTSTRADINGREMARKSDTL;
            ModuleTitle = "POINTSTRADINGREMARKSDTL";
            TitleName = Lang.typePOINTSTRADINGREMARKSDTL_Core;
            base.Set_ViewModel();
        }

        private long __pointsTradingRid;
        public long PointsTradingRid {
            get { return this.__pointsTradingRid; }
            set { Set(() => PointsTradingRid, ref __pointsTradingRid, value); }
        }

        private GetPointsTradingRemarksResult __pointsTradingRemarksResult;
        public GetPointsTradingRemarksResult PointsTradingRemarksResult {
            get { return __pointsTradingRemarksResult; }
            set { Set(() => PointsTradingRemarksResult, ref __pointsTradingRemarksResult, value); }
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);

            this.OnLoaded();
        }

        public async void OnLoaded() {
            PointsTradingRemarksResult = new GetPointsTradingRemarksResult();

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                if (ParamIn.bRowID > 0) {
                    bool hasError = await this.LoadData(ParamIn.bRowID);
                    if (hasError) {
                        base.PopupClose();
                        return;
                    }
                }
            } else {
                if ((ParamIn.bData as GetPointsTradingRemarksLstResult) != null) {
                    PointsTradingRid = (ParamIn.bData as GetPointsTradingRemarksLstResult).wPointsTradingRid;
                } else {
                    PointsTradingRid = (ParamIn.bData as GetPointsTradingResult).RowID;
                }
                PointsTradingRemarksResult.wStatus = 'A';
            }
            base.Preload();
        }

        private async Task<bool> LoadData(long pRID) {
            bool hasError = false;
            if (pRID > 0) {
                GetPointsTradingRemarksRp _pointsTradingRemar = null;
                _pointsTradingRemar = await Task.Factory.StartNew(() => this.LoadPointsTradingRemarks(pRID));

                hasError = this.LoadPointsTradingRemarksCallback(_pointsTradingRemar);

            } else {
                hasError = true;
                ShowMessage(DialogType.Error, string.Format(Lang.txtMsgNoRecord, pRID));
            }
            return hasError;
        }

        private GetPointsTradingRemarksRp LoadPointsTradingRemarks(long pRID) {
            GetPointsTradingRemarksRt _rt = new GetPointsTradingRemarksRt() {
                pRowID = pRID,
                bIp = LoginInfo.wCurrentIp
            };
            return __repository.GetPointsTradingRemarks(_rt);
        }

        private bool LoadPointsTradingRemarksCallback(GetPointsTradingRemarksRp _rp) {
            bool hasError = false;
            try {
                if (_rp?.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        GetPointsTradingRemarksResult[] _lst = _rp.wLst;
                        PointsTradingRemarksResult = _lst.FirstOrDefault();
                        PointsTradingRid = _lst.FirstOrDefault().wPointsTradingRid;
                    }
                } else {
                    hasError = true;
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }

            } catch (Exception ex) {
                hasError = true;
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }

            return hasError;
        }

        #region Command

        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(PointsTradingRemarksResult.wRemarks)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wRemarks)));
                return false;
            }
            return base.Before_SaveCommand();
        }

        public async override void Run_SaveCommand() {
            try {
                bool isNoError = await SaveResults();
                if (isNoError) {
                    Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Points Trading Remarks Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }

        private async Task<bool> SaveResults() {
            try {
                PointsTradingRemarksResult.wPointsTradingRid = PointsTradingRid;
                PointsTradingRemarksResult.wUpdBy = base.UpdateUserRid ?? 0;
                PointsTradingRemarksResult.wUpdDt = DateTime.UtcNow.AddHours(8);
                if (ParamIn.bActionType == ActionType.INSERT) {
                    PointsTradingRemarksResult.RowID = 0;
                    PointsTradingRemarksResult.wCrtBy = (long)LoginInfo.wUserRid;
                    PointsTradingRemarksResult.wCrtDt = PointsTradingRemarksResult.wUpdDt;
                }

                SetPointsTradingRemarksRt _rt = new SetPointsTradingRemarksRt();
                GetPointsTradingRemarksResult[] _lst = new GetPointsTradingRemarksResult[1];
                _lst[0] = PointsTradingRemarksResult;
                _rt.bIp = LoginInfo.wCurrentIp;
                _rt.pLst = _lst;
                SetPointsTradingRemarksRp _rp = __repository.SetPointsTradingRemarks(_rt, ParamIn.bActionType);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Points Trading Remarks Details", ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        PointsTradingRemarksResult.RowID = _rp.wLst.FirstOrDefault().RowID;

                        if (ParamIn.bActionType == ActionType.INSERT) {
                            await this.LoadData(_rp.wLst.FirstOrDefault().RowID);
                        }
                    }
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Points Trading Remarks Details", ParamIn.bActionType.ToString(), ex.Message));
                return false;
            }
            return true;
        }
        #endregion

    }

}
