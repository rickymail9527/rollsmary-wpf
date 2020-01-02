using RollsMary.Base.ViewModel;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;

namespace RollsMary.Operate.ViewModel.Popup {

    public class PopupOperateSMSPreviewViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupOperateSMSPreviewViewModel>(TypeKey);
        }

        #region private properties
        #endregion private properties

        #region requests
        #endregion requests

        //Constructor
        public PopupOperateSMSPreviewViewModel() {

        }


        #region commands
        #endregion commands

        #region getters and setters
        private SMSResultModel _SMSResultData = null;
        public SMSResultModel SMSResultData {
            get { return _SMSResultData; }
            set { Set(() => SMSResultData, ref _SMSResultData, value); }
        }

        private List<Share.Models.SMS.SetSMSModel> _SetSMSLst = null;
        public List<Share.Models.SMS.SetSMSModel> SetSMSLst {
            get { return _SetSMSLst; }
            set { Set(() => SetSMSLst, ref _SetSMSLst, value); }
        }
        #endregion

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POPUPOPERATESMSPREVIEW;
            TitleName = Lang.typePOPUPOPERATESMSPREVIEW_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {

            if (ParamIn != null && ParamIn as ModelBase != null && ParamIn.bData as List<Share.Models.SMS.SetSMSModel> != null) {
                SetSMSLst = ParamIn.bData as List<Share.Models.SMS.SetSMSModel>;

                if (ParamIn.bFunctionCd == ViewModelCode.POPUPOPERATESMSPREVIEW) {
                    FunctionCd = ViewModelCode.POPUPOPERATESMSPREVIEW;
                } else {
                    FunctionCd = ViewModelCode.OPERATESMSPREVIEW_POPUP;
                    base.Set_ViewModel();
                }

                if (SetSMSLst != null && SetSMSLst.Count > 0) {
                    LoadSMSPreviewData();
                }
            }
            base.Preload();
        }

        public override void Run_SMSCommand() {
            SendSMS();
            base.Run_SMSCommand();
        }

        #endregion public functions

        #region private functions

        private async void LoadSMSPreviewData() {
            IsBusy = true;
            try {
                SMSResultData = await SMSPreviewOperateDb(SetSMSLst, false, null, null, true, true);
                if (SMSResultData != null && SMSResultData.SMSDataList != null && SMSResultData.SMSDataList.Count > 0) {
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + ex.Message);
            } finally {
                IsBusy = false;
            }

        }

        private void SendSMS() {
            try {
                if (SMSResultData != null && SMSResultData.SMSDataList.Count > 0) {
                    SendSMSOperateDb(SetSMSLst, false, null, null, true);
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + ex.Message);
            }
        }
        #endregion private functions

    }
}