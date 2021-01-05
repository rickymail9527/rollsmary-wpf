using RollsMary.Foreign.ForeignService;
using RollsMary.Share.Class;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace RollsMary.Foreign.Service {
    public class ForeignRepository : IForeignRepository {
        private ForeignServiceClient CreateClient() {
            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            ForeignServiceClient _client = new ForeignServiceClient(_certBaseBinding, ConnectionSet.ForeignEndpointAddress);
            Share.Utils.ConfigureCustomBinding<IForeignService>(_client);
            return _client;
        }

        public async Task<GetForeignTourLstRp> GetForeignTourLst(GetForeignTourLstRt pRt) {
            GetForeignTourLstRp _rtn = new GetForeignTourLstRp();
            try {
                using (var _client = CreateClient()) {
                    _rtn = await _client.GetForeignTourLstAsync(pRt);
                }
            } catch (Exception _ex) {
                throw _ex;
            }
            return _rtn;
        }

        public async Task<GetForeignTourByRowIdRp> GetForeignTourByRowId(GetByRowIdRt pRt) {
            GetForeignTourByRowIdRp _rtn = new GetForeignTourByRowIdRp();
            try {
                using (var _client = CreateClient()) {
                    _rtn = await _client.GetForeignTourByRowIdAsync(pRt);
                }
            } catch (Exception _ex) {
                throw _ex;
            }
            return _rtn;
        }

        public async Task<GetForeignTourDtlByRIDRp> GetForeignTourDtlByRID(GetByRowIdRt pRt) {
            GetForeignTourDtlByRIDRp _rtn = new GetForeignTourDtlByRIDRp();
            try {
                using (var _client = CreateClient()) {
                    _rtn = await _client.GetForeignTourDtlByRIDAsync(pRt);
                }
            } catch (Exception _ex) {
                throw _ex;
            }
            return _rtn;
        }

        public async Task<GetForeignTourDtlByTourRIDRp> GetForeignTourDtlByTourRID(GetByRowIdRt pRt) {
            GetForeignTourDtlByTourRIDRp _rtn = new GetForeignTourDtlByTourRIDRp();
            try {
                using (var _client = CreateClient()) {
                    _rtn = await _client.GetForeignTourDtlByTourRIDAsync(pRt);
                }
            } catch (Exception _ex) {
                throw _ex;
            }
            return _rtn;
        }

        public async Task<GetForeignGameSiteListRp> GetForeignGameSiteList() {
            GetForeignGameSiteListRp _rtn = new GetForeignGameSiteListRp();
            try {
                using (var _client = CreateClient()) {
                    _rtn = await _client.GetForeignGameSiteListAsync();
                }
            } catch (Exception _ex) {
                throw _ex;
            }
            return _rtn;
        }

        public async Task<GetForeignTourByRowIdRp> SetForeignTour(SetForeignTourRt pRt) {
            GetForeignTourByRowIdRp _rtn = new GetForeignTourByRowIdRp();
            try {
                using (var _client = CreateClient()) {
                    _rtn = await _client.SetForeignTourAsync(pRt);
                }
            } catch (Exception _ex) {
                throw _ex;
            }
            return _rtn;
        }

        public async Task<SetBaseRp> SetForeignTourDtl(SetForeignTourDtlRt pRt) {
            SetBaseRp _rtn = new SetBaseRp();
            try {
                using (var _client = CreateClient()) {
                    _rtn = await _client.SetForeignTourDtlAsync(pRt);
                }
            } catch (Exception _ex) {
                throw _ex;
            }
            return _rtn;
        }

        public async Task<GetForeignGameSiteLstRp> GetForeignGameSiteLst(string pCurrCode, string pGameSiteCode, int pPageNum, int pPageSize) {
            GetForeignGameSiteLstRp _rtn = new GetForeignGameSiteLstRp();
            try {
                using (var _client = CreateClient()) {
                    _rtn = await _client.GetForeignGameSiteLstAsync(
                        new GetForeignGameSiteLstRt() {
                            pCurrCode = pCurrCode,
                            pGameSiteCode = pGameSiteCode,
                            bPageNum = pPageNum,
                            bPageSize = pPageSize
                        });
                }
            } catch (Exception _ex) {
                throw _ex;
            }
            return _rtn;
        }

        public async Task<GetForeignGameSite_ByRowIDRp> GetForeignGameSite_ByRowID(long? pRowId) {
            GetForeignGameSite_ByRowIDRp _rtn = new GetForeignGameSite_ByRowIDRp();
            try {
                using (var _client = CreateClient()) {
                    _rtn = await _client.GetForeignGameSite_ByRowIDAsync(new GetByRowIdRt() { RowID = pRowId ?? 0 });
                }
            } catch (Exception _ex) {
                throw _ex;
            }
            return _rtn;
        }

        public async Task<GetForeignGameSiteDtl_ByGameSiteRowIDRp> GetForeignGameSiteDtl_ByGameSiteRowID(long? pRowId) {
            GetForeignGameSiteDtl_ByGameSiteRowIDRp _rtn = new GetForeignGameSiteDtl_ByGameSiteRowIDRp();
            try {
                using (var _client = CreateClient()) {
                    _rtn = await _client.GetForeignGameSiteDtl_ByGameSiteRowIDAsync(new GetByRowIdRt() { RowID = pRowId ?? 0 });
                }
            } catch (Exception _ex) {
                throw _ex;
            }
            return _rtn;
        }

        public async Task<GetForeignGameSiteDtl_ByRowIDRp> GetForeignGameSiteDtl_ByRowID(long? pRowId) {
            GetForeignGameSiteDtl_ByRowIDRp _rtn = new GetForeignGameSiteDtl_ByRowIDRp();
            try {
                using (var _client = CreateClient()) {
                    _rtn = await _client.GetForeignGameSiteDtl_ByRowIDAsync(new GetByRowIdRt() { RowID = pRowId ?? 0 });
                }
            } catch (Exception _ex) {
                throw _ex;
            }
            return _rtn;
        }

        public async Task<SetBaseRp> SetForeignGameSite(List<GetForeignGameSiteResult> pData, ActionType pActionType) {
            SetBaseRp _rtn = new SetBaseRp();
            try {
                using (var _client = CreateClient()) {
                    _rtn = await _client.SetForeignGameSiteAsync(new SetForeignGameSiteRt() {
                        pData = pData.ToArray(),
                        bActionType = pActionType == ActionType.INSERT ? 'I' : (pActionType == ActionType.EDIT ? 'U' : 'D'),
                        bMainCompNo = LoginInfo.wCompMainNo
                    });
                }
            } catch (Exception _ex) {
                throw _ex;
            }
            return _rtn;
        }

        public async Task<SetBaseRp> SetForeignGameSiteDtl(List<GetForeignGameSiteDtl_ByRowIDResult> pData, ActionType pActionType) {
            SetBaseRp _rtn = new SetBaseRp();
            try {
                using (var _client = CreateClient()) {
                    _rtn = await _client.SetForeignGameSiteDtlAsync(new SetForeignGameSiteDtlRt() {
                        pData = pData.ToArray(),
                        bActionType = pActionType == ActionType.INSERT ? 'I' : (pActionType == ActionType.EDIT ? 'U' : 'D'),
                        bMainCompNo = LoginInfo.wCompMainNo
                    });
                }
            } catch (Exception _ex) {
                throw _ex;
            }
            return _rtn;
        }

        public async Task<GetForeignTranDtlRp> GetForeignTranDtlAsync(GetForeignTranDtlRt pRt) {
            GetForeignTranDtlRp _rtn = new GetForeignTranDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetForeignTranDtlAsync(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetForeignTranAgentRp> GetForeignTranAgentAsync(GetForeignRt pRt) {
            GetForeignTranAgentRp _rtn = new GetForeignTranAgentRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetForeignTranAgentAsync(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetForeignTranDtlInOutRp> GetForeignTranDtlInOutAsync(GetForeignRt pRt) {
            GetForeignTranDtlInOutRp _rtn = new GetForeignTranDtlInOutRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetForeignTranDtlInOutAsync(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetForeignSiteCommDrinkRp> GetForeignSiteCommDrinkAsync(GetForeignSiteCommDrinkRt pRt) {
            GetForeignSiteCommDrinkRp _rtn = new GetForeignSiteCommDrinkRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetForeignSiteCommDrinkAsync(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetForeignTranSettleRp> GetForeignTranSettleAsync(GetForeignRt pRt) {
            GetForeignTranSettleRp _rtn = new GetForeignTranSettleRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetForeignTranSettleAsync(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<SetForeignRp> SetForeign(SetForeignRt pRt) {
            SetForeignRp _rtn = new SetForeignRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetForeignAsync(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public SetForeignSettleRp SetForeignSettle(SetForeignSettleRt pRt) {
            SetForeignSettleRp _rtn = new SetForeignSettleRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetForeignSettle(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetForeignTourByTourNoRp> GetForeignTourByTourNoAsync(GetForeignRt pRt) {
            GetForeignTourByTourNoRp _rtn = new GetForeignTourByTourNoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetForeignTourByTourNoAsync(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetIOU_ForeignRp> GetIOU_Foreign(int? pCompNo, string pAgentCodeIn, string pRollTranNo, DateTime? pStartDateTime, string pCurrCode, string pCurrCodeAvailable) {
            GetIOU_ForeignRp _rtn = new GetIOU_ForeignRp();
            using (var _client = CreateClient()) {
                try {
                    GetIOU_ForeignRt _rt = new GetIOU_ForeignRt() {
                        pCompNo = pCompNo,
                        pAgentCodeIn = pAgentCodeIn,
                        pRollTranNo = pRollTranNo,
                        pStartDateTime = pStartDateTime,
                        pCurrCode = pCurrCode,
                        pCurrCodeAvailable = pCurrCodeAvailable
                    };
                    _rtn = await _client.GetIOU_ForeignAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<SetRollTranSMSStatusForeignRp> SetRollTranSMSStatusForeign(long? pRollTranRid) {
            SetRollTranSMSStatusForeignRp _rtn = new SetRollTranSMSStatusForeignRp();
            using (var _client = CreateClient()) {
                try {
                    SetRollTranSMSStatusForeignRt _rt = new SetRollTranSMSStatusForeignRt() {
                        pRollTranRid = pRollTranRid,
                    };
                    _rtn = await _client.SetRollTranSMSStatusForeignAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }


        #region V2
        public async Task<GetForeignTranDtlRollRp> GetForeignTranDtlRollAsync(GetForeignTranDtlRollRt pRt) {
            GetForeignTranDtlRollRp _rtn = new GetForeignTranDtlRollRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetForeignTranDtlRollAsync(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<SetForeignV2Rp> SetForeignV2(SetForeignV2Rt pRt) {
            SetForeignV2Rp _rtn = new SetForeignV2Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetForeignV2Async(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetForeignTranDtl_ByRowIDRp> GetForeignTranDtl_ByRowID(long? pRowId) {
            GetForeignTranDtl_ByRowIDRp _rtn = new GetForeignTranDtl_ByRowIDRp();
            try {
                using (var _client = CreateClient()) {
                    _rtn = await _client.GetForeignTranDtl_ByRowIDAsync(new GetByRowIdRt() { RowID = pRowId ?? 0 });
                }
            } catch (Exception _ex) {
                throw _ex;
            }
            return _rtn;
        }

        public async Task<SetForeignSettleV2Rp> SetForeignSettleV2Async(SetForeignSettleV2Rt pRt) {
            SetForeignSettleV2Rp _rtn = new SetForeignSettleV2Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetForeignSettleV2Async(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public SetForeignSettleV2Rp SetForeignSettleV2(SetForeignSettleV2Rt pRt) {
            SetForeignSettleV2Rp _rtn = new SetForeignSettleV2Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetForeignSettleV2(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetForeignTranDtlV2Rp> GetForeignTranDtlV2Async(GetForeignTranDtlRt pRt) {
            GetForeignTranDtlV2Rp _rtn = new GetForeignTranDtlV2Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetForeignTranDtlV2Async(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetForeignTranDtl_ByRefNoRp> GetForeignTranDtl_ByRefNoAsync(GetForeignTranDtlRt pRt) {
            GetForeignTranDtl_ByRefNoRp _rtn = new GetForeignTranDtl_ByRefNoRp();
            try {
                using (var _client = CreateClient()) {
                    _rtn = await _client.GetForeignTranDtl_ByRefNoAsync(pRt);
                }
            } catch (Exception _ex) {
                throw _ex;
            }
            return _rtn;
        }

        public async Task<GetForeignTranSettleV2Rp> GetForeignTranSettleV2Async(GetForeignRt pRt) {
            GetForeignTranSettleV2Rp _rtn = new GetForeignTranSettleV2Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetForeignTranSettleV2Async(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }
        #endregion

    }
}
