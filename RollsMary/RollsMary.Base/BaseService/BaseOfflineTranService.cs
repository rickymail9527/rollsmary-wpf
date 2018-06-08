using Newtonsoft.Json;
using RollsMary.Base.BaseService;
using RollsMary.Base.Service;
using RollsMary.Share.Global;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Xml.Linq;

namespace RollsMary.Base.ViewModel {
    public partial class ViewModelBase : GalaSoft.MvvmLight.ViewModelBase, IDisposable {
        public async void BaseSetOfflineTranCompleted(long pOfflineTranRID) {
            List<GetOfflineTranResult> _lst = new List<GetOfflineTranResult>();

            try {
                //Only Offline mode will execute
                if (pOfflineTranRID > 0) {
                    BaseRepository _repository = new BaseRepository();

                    GetOfflineTranRp _rtn = await _repository.GetOfflineTranAsync(new GetOfflineTranRt() { pRowID = pOfflineTranRID });
                    if (_rtn.msg == "OK" && _rtn.wLst.Count() > 0) {
                        _lst = _rtn.wLst.ToList();
                        _lst.ForEach(q => {
                            q.wIsCompletedTran = 'Y';
                            q.RecordState = "U";
                        }); // Update Completed Tran

                        SetOfflineTranRt _rt = new SetOfflineTranRt() {
                            pLst = _lst.ToArray(),
                            bMainCompNo = LoginInfo.wCompNo
                        };
                        SetOfflineTranRp _u = await _repository.SetOfflineTranAsync(_rt);
                    }
                }
            } catch (Exception _ex) {
                throw _ex;
            }
        }

        public void BaseSetOfflineInfo(string pType, string pSPName, string pGuid, object pParamObj, char pIsSkipBatchNTran, ref long pOfflineTranRID, ref int pOfflineTranMaxSeq, XElement pParamObjUpdate = null, XElement pOfflineRIDMappingXML = null) {
            try {
                //Only Offline mode will execute
                if (!LoginInfo.wIsOffline)
                    return;

                BaseRepository _repository = new BaseRepository();
                string _paramJSON = JsonConvert.SerializeObject(pParamObj);

                SetOfflineInfoRt _rt = new SetOfflineInfoRt() {
                    bMainCompNo = LoginInfo.wCompNo,
                    bCageCodeIn = LoginInfo.wCageCodeIn,
                    pType = pType,
                    pSPName = pSPName,
                    pGuid = pGuid,
                    pParamJSON = _paramJSON,
                    pParamUpdate = pParamObjUpdate == null ? string.Empty : pParamObjUpdate.ToString(),
                    pOfflineRIDMappingXML = pOfflineRIDMappingXML,
                    pIsSkipBatchNTran = pIsSkipBatchNTran,
                    bOfflineTranRID = pOfflineTranRID,
                    bOfflineTranMaxSeq = pOfflineTranMaxSeq
                };

                SetOfflineInfoRp _rtn = _repository.SetOfflineInfo(_rt);

                if (_rtn.msg == "OK") {
                    pOfflineTranRID = _rtn.wOfflineTranRID ?? 0;
                    pOfflineTranMaxSeq = _rtn.wOfflineTranMaxSeq ?? 0;
                }
            } catch (Exception _ex) {
                throw _ex;
            }
        }
    }
}
