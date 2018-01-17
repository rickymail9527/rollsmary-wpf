using CRM.Other.OtherService;
using CRM.Other.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Linq;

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
        private IOtherRepository _repository;     
        #endregion private properties
        public PointsTradingRemarksDtlViewModel(IOtherRepository pRepository) {
            _repository = pRepository;
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POINTSTRADINGREMARKSDTL;
            ModuleTitle = "POINTSTRADINGREMARKSDTL";
            TitleName = Lang.typePOINTSTRADINGREMARKSDTL_Core;
            base.Set_ViewModel();
        }
        
        private long _PointsTradingRid;
        public long PointsTradingRid {
            get { return this._PointsTradingRid; }
            set {
                Set(() => PointsTradingRid, ref _PointsTradingRid, value);

            }
        }
          
     
        private GetPointsTradingRemarksResult __PointsTradingRemarksResultData;
        public GetPointsTradingRemarksResult PointsTradingRemarksResultData {
            get { return __PointsTradingRemarksResultData; }
            set {
                Set(() => PointsTradingRemarksResultData, ref __PointsTradingRemarksResultData, value);
                RaisePropertyChanged("PointsTradingRemarksResultData");
            }
        }     

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);
            PointsTradingRemarksResultData = new GetPointsTradingRemarksResult();
                        
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                if (ParamIn.bRowID > 0) {
                    LoadPointsTradingRemarks(ParamIn.bRowID);                   
                } 
            } else {                
                if ((ParamIn.bData as GetPointsTradingRemarksLstResult) != null) {
                    PointsTradingRid = (ParamIn.bData as GetPointsTradingRemarksLstResult).wPointsTradingRid;
                } else {
                    PointsTradingRid = (ParamIn.bData as GetPointsTradingResult).RowID;
                }
                PointsTradingRemarksResultData.wStatus = 'A';
            }    
            base.Preload();
        }

        private async void LoadPointsTradingRemarks(long pRID) {
            try {

                GetPointsTradingRemarksRt _rt = new GetPointsTradingRemarksRt() {
                    pRowID =pRID,
                    bIp = LoginInfo.wCurrentIp
                };
                GetPointsTradingRemarksRp _u = await _repository.GetPointsTradingRemarksAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetPointsTradingRemarksResult[] _lst = _u.wLst;
                        PointsTradingRemarksResultData = _lst.FirstOrDefault();
                        PointsTradingRid = _lst.FirstOrDefault().wPointsTradingRid;                        
                    } 
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }
        #region Command

        //#region SaveCommand
        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(PointsTradingRemarksResultData.wRemarks)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wRemarks)));
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                bool isNoError = SaveResults();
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
     
        private bool SaveResults() {
            try {
                PointsTradingRemarksResultData.wPointsTradingRid = PointsTradingRid;                
                PointsTradingRemarksResultData.wUpdBy = base.UpdateUserRid ?? 0;
                PointsTradingRemarksResultData.wUpdDt = DateTime.UtcNow.AddHours(8);
                if (ParamIn.bActionType == ActionType.INSERT) {
                    PointsTradingRemarksResultData.RowID = 0;
                    PointsTradingRemarksResultData.wCrtBy = (long)LoginInfo.wUserRid;
                    PointsTradingRemarksResultData.wCrtDt = PointsTradingRemarksResultData.wUpdDt;
                }

                SetPointsTradingRemarksRt _rt = new SetPointsTradingRemarksRt();
                GetPointsTradingRemarksResult[] _lst = new GetPointsTradingRemarksResult[1];
                _lst[0] = PointsTradingRemarksResultData;
                _rt.bIp = LoginInfo.wCurrentIp;
                _rt.pLst = _lst;
                SetPointsTradingRemarksRp _rp = _repository.SetPointsTradingRemarks(_rt, ParamIn.bActionType);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Points Trading Remarks Details", ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        PointsTradingRemarksResultData.RowID = _rp.wLst.FirstOrDefault().RowID;

                        if (ParamIn.bActionType == ActionType.INSERT) {
                            LoadPointsTradingRemarks(_rp.wLst.FirstOrDefault().RowID);                            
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
