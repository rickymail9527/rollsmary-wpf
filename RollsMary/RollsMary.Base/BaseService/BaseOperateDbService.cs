using RollsMary.Base.BaseService;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;

namespace RollsMary.Base.ViewModel {
    public partial class ViewModelBase : GalaSoft.MvvmLight.ViewModelBase, IDisposable {
        public async void Call_ExcelExport_OperateDb(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            string _taskKey = Variable.Get_IncrementTaskKey("Report");
            bool _isNoData = false;
            GetBaseExcelExportRp _grp = new GetBaseExcelExportRp();

            try {
                GenBaseAccessTokenRp _rp = await _repository.GenBaseAccessToken(pParam);

                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    this.IsBusy = true;
                    SetTaskInProgress(true, "Excel", _taskKey, Utils.GetLangByKey("type" + pFunctionCd + "_Report"), true, null, "", "", null);
                    _grp = await _repository.GetBaseExcelExport(_rp.bToken);
                    if (_grp.msg == "OK") {
                        if (_grp.pData == null || _grp.pData.Length == 0) {
                            _isNoData = true;
                            throw new RollsMary.Share.Helper.CustomException(Lang.global_msgNoRecord);
                        }

                        Open_Files(_grp.pData, pFunctionCd, ExportFileType.EXCEL, 0);
                    } else {
                        _isNoData = true;
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
                    }
                } else {
                    //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                }
            } catch (RollsMary.Share.Helper.CustomException _ce) {
                _isNoData = true;
                ShowMessage(_ce.dialogType, _ce.Message);
            } catch (Exception ex) {
                _isNoData = true;
                throw ex;
            } finally {
                this.IsBusy = false;
                bool _isShowMsg = (_isNoData) ? false : true;
                bool _isRemoveProgress = (_isNoData) ? true : false;
                SetTaskInProgress(false, "Excel", _taskKey, Utils.GetLangByKey("type" + pFunctionCd + "_Report"), true, new ModelBase() { bData = _grp.pData, bFunctionCd = pFunctionCd, bActionType = ActionType.EXPORT }, "RollsMary.Report.dll", "RollsMary.Report.View.ReportOperationView", null, _isRemoveProgress, _isShowMsg);
            }
        }
    }
}
