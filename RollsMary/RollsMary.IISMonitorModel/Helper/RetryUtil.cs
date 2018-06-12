using Newtonsoft.Json;
using RollsMary.IISMonitorModel.DataContext;
using RollsMary.IISMonitorModel.Infos;
using RollsMary.IISMonitorModel.RequestModels;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.IISMonitorModel.Helper {

    /// <summary>
    /// A library for executing statement, skipping finished statement, finding the last failed statement
    /// </summary>
    public class RetryUtil {
        private int __compNo;
        private GetOfflineStepLogLstResult __currentStep;
        private Dictionary<string, string> __paramDict;
        private RollsMaryInfo __repository;

        public GetOfflineStepLogLstResult CurrentStep {
            get { return __currentStep; }
            set { }
        }

        public Dictionary<string, string> ParamDict {
            get { return __paramDict; }
            set { }
        }

        /// <summary>
        /// Constructor initialization
        /// </summary>
        /// <param name="pRepository"></param>
        /// <param name="pCompNo"></param>
        public RetryUtil(RollsMaryInfo pRepository, int pCompNo) {
            __repository = pRepository;
            __compNo = pCompNo;

            InitCurrentStep();
        }

        private void InitCurrentStep() {
            __currentStep = new GetOfflineStepLogLstResult() {
                RowID = 0,
                wOfflineStepRID = 0,
                wStepCode = string.Empty,
                wStepDesc = string.Empty,
                wTranRID = 0,
                wCompNo = __compNo,
                wStatus = 'C',
                wParams = string.Empty,
                wUpdDt = DateTime.UtcNow.AddHours(8),
                wDtlRID = 0,
                wStartDateTime = DateTime.UtcNow.AddHours(8),
                wEndDateTime = DateTime.UtcNow.AddHours(8),
                wRemark = string.Empty,
                RecordState = "I"
            };
            __paramDict = new Dictionary<string, string>();
        }

        /// <summary>
        /// Log every statement result
        /// </summary>
        private void SetOfflineLog() {
            try {
                if (CurrentStep == null)
                    return;

                List<GetOfflineStepLogDtlResult> _lst = new List<GetOfflineStepLogDtlResult>() {
                    new GetOfflineStepLogDtlResult() {
                        RowID = CurrentStep.RowID,
                        wOfflineStepRID = CurrentStep.wOfflineStepRID,
                        wTranRID = CurrentStep.wTranRID,
                        wCompNo = CurrentStep.wCompNo,
                        wStatus = CurrentStep.wStatus,
                        wParams = CurrentStep.wParams,
                        wUpdDt = CurrentStep.wUpdDt,
                        wStartDateTime = CurrentStep.wStartDateTime,
                        wEndDateTime = CurrentStep.wEndDateTime,
                        wRemark = CurrentStep.wRemark,
                        RecordState = CurrentStep.RecordState
                    }
                };

                int? _errCode = null;
                string _errMsg = string.Empty;

                SetOfflineLogRt _rt = new SetOfflineLogRt() {
                    pLst = _lst,
                    pMainCompNo = __compNo
                };

                __repository.SetOfflineLog(_rt, ref _errCode, ref _errMsg);

                if (_errCode > 0) {
                    throw new Exception(_errMsg);
                }
            } catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
            }
        }

        /// <summary>
        /// Get the last failed log
        /// </summary>
        public void GetOfflineStepLogLst() {
            try {
                GetOfflineStepLogLstRt _rt = new GetOfflineStepLogLstRt() {
                    pCompNo = __compNo,
                    pStatus = 'O'
                };

                List<GetOfflineStepLogLstResult> _rtn = new List<GetOfflineStepLogLstResult>();

                _rtn = __repository.GetOfflineStepLogLst(_rt);
                if (_rtn != null && _rtn.Count() > 0) {
                    // Last failed log is a MUST
                    __currentStep = _rtn.FirstOrDefault();

                    // Reinitial for retry
                    __currentStep.RecordState = "U";
                    __currentStep.wStatus = 'C';
                    __currentStep.wRemark = string.Empty;
                    __paramDict = JsonConvert.DeserializeObject<Dictionary<string, string>>(__currentStep.wParams);
                }
            } catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
            }
        }

        /// <summary>
        /// The main logic of retrying, logging, executing statement
        /// </summary>
        /// <param name="pCurrentStep"></param>
        /// <param name="pAction"></param>
        public void Run(long? pCurrentStep, List<long> pStepIncluded, Action pAction, long? pTranRID = 0) {
            if (CurrentStep.wOfflineStepRID == 0 || CurrentStep.wOfflineStepRID == pCurrentStep) {
                CurrentStep.wStartDateTime = DateTime.UtcNow.AddHours(8);

                //Set current statement detail
                CurrentStep.wOfflineStepRID = (long)pCurrentStep;
                CurrentStep.wTranRID = (long)pTranRID;
                CurrentStep.wStatus = 'C';
            }

            // Skip step use
            if (CurrentStep.wOfflineStepRID == 0 || pStepIncluded.Contains(CurrentStep.wOfflineStepRID)) {
                //Excuete a statement
                pAction.Invoke();
            }

            if (CurrentStep.wOfflineStepRID == 0 || CurrentStep.wOfflineStepRID == pCurrentStep) {
                CurrentStep.wEndDateTime = DateTime.UtcNow.AddHours(8);

                //Log current statement
                SetOfflineLog();

                //Reset log for next statement
                InitCurrentStep();
            }
        }

        public void SetCurrentStepFailed(string pRemark, Dictionary<string, string> pParams = null) {
            CurrentStep.wStatus = 'O';
            CurrentStep.wRemark = pRemark;
            CurrentStep.wParams = pParams == null ? string.Empty : JsonConvert.SerializeObject(pParams);
        }
    }
}