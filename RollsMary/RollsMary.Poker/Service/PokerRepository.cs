using RollsMary.Poker.PokerService;
using RollsMary.Share.Class;
using RollsMary.Share.Global;
using System;
using System.Threading.Tasks;

namespace RollsMary.Poker.Service {
    public class PokerRepository : IPokerRepository {

        private PokerServiceClient CreateClient() {
            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            PokerServiceClient _client = new PokerServiceClient(_certBaseBinding, ConnectionSet.PokerEndpointAddress);
            Share.Utils.ConfigureCustomBinding<IPokerService>(_client);
            return _client;
        }


        public async Task<SetProcessPokerAddCapitalRequestRp> SetProcessPokerAddCapitalRequestAsync(SetProcessPokerAddCapitalRequestRt pRt) {
            SetProcessPokerAddCapitalRequestRp _rtn = new SetProcessPokerAddCapitalRequestRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetProcessPokerAddCapitalRequestAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }


        public async Task<GetPokerTranLstRp> GetPokerTranLstAsync(GetPokerTranLstRt pRt) {
            GetPokerTranLstRp _rtn = new GetPokerTranLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPokerTranLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetPokerTranLstRp GetPokerTranLst(GetPokerTranLstRt pRt) {
            GetPokerTranLstRp _rtn = new GetPokerTranLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPokerTranLst(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        //public async Task<GetPokerInsuranceTranDtl_byInsRIDRp> GetPokerInsuranceTranDtl_byInsRIDAsync(GetPokerInsuranceTranDtl_byInsRIDRt pRt) {
        //    GetPokerInsuranceTranDtl_byInsRIDRp _rtn = new GetPokerInsuranceTranDtl_byInsRIDRp();
        //    using (var _client = CreateClient()) {
        //        try {
        //            _rtn = await _client.GetPokerInsuranceTranDtl_byInsRIDAsync(pRt);
        //        } catch (Exception ex) {
        //            throw ex;
        //        }
        //    }
        //    return _rtn;
        //}


        //public async Task<GetPokerInsuranceTranDtlRp> GetPokerInsuranceTranDtlAsync(GetPokerInsuranceTranDtlRt pRt) {
        //    GetPokerInsuranceTranDtlRp _rtn = new GetPokerInsuranceTranDtlRp();
        //    using (var _client = CreateClient()) {
        //        try {
        //            _rtn = await _client.GetPokerInsuranceTranDtlAsync(pRt);
        //        } catch (Exception ex) {
        //            throw ex;
        //        }
        //    }
        //    return _rtn;
        //}
        public async Task<GetPokerTranAgentLstbyFilterRp> GetPokerTranAgentLstbyFilterAsync(GetPokerTranAgentLstbyFilterRt pRt) {
            GetPokerTranAgentLstbyFilterRp _rtn = new GetPokerTranAgentLstbyFilterRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPokerTranAgentLstbyFilterAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        //public async Task<GenPokerInsuranceRatioLstRp> GenPokerInsuranceRatioLstAsync(GenPokerInsuranceRatioLstRt pRt) {
        //    GenPokerInsuranceRatioLstRp _rtn = new GenPokerInsuranceRatioLstRp();
        //    using (var _client = CreateClient()) {
        //        try {
        //            _rtn = await _client.GenPokerInsuranceRatioLstAsync(pRt);
        //        } catch (Exception ex) {
        //            throw ex;
        //        }
        //    }
        //    return _rtn;
        //}

        //public async Task<GetPokerInsuranceTran_ByInsTranRIDRp> GetPokerInsuranceTran_ByInsTranRIDAsync(GetPokerInsuranceTran_ByInsTranRIDRt pRt) {
        //    GetPokerInsuranceTran_ByInsTranRIDRp _rtn = new GetPokerInsuranceTran_ByInsTranRIDRp();
        //    using (var _client = CreateClient()) {
        //        try {
        //            _rtn = await _client.GetPokerInsuranceTran_ByInsTranRIDAsync(pRt);
        //        } catch (Exception ex) {
        //            throw ex;
        //        }
        //    }
        //    return _rtn;
        //}

        //public async Task<SetPokerInsuranceTranRp> SetPokerInsuranceTranAsync(SetPokerInsuranceTranRt pRt) {
        //    SetPokerInsuranceTranRp _rtn = new SetPokerInsuranceTranRp();
        //    using (var _client = CreateClient()) {
        //        try {
        //            pRt.bMainCompNo = LoginInfo.wCompMainNo;
        //            _rtn = await _client.SetPokerInsuranceTranAsync(pRt);
        //        } catch (Exception ex) {
        //            throw ex;
        //        }
        //    }
        //    return _rtn;
        //}

        public async Task<SetProcessPokerTranRp> SetProcessPokerTranAsync(SetProcessPokerTranRt pRt) {
            SetProcessPokerTranRp _rtn = new SetProcessPokerTranRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetProcessPokerTranAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }


        //public async Task<SetPokerInsuranceRatioRp> SetPokerInsuranceRatioAsync(SetPokerInsuranceRatioRt pRt) {
        //    SetPokerInsuranceRatioRp _rtn = new SetPokerInsuranceRatioRp();
        //    using (var _client = CreateClient()) {
        //        try {
        //            pRt.bMainCompNo = LoginInfo.wCompMainNo;
        //            _rtn = await _client.SetPokerInsuranceRatioAsync(pRt);
        //        } catch (Exception ex) {
        //            throw ex;
        //        }
        //    }
        //    return _rtn;
        //}

        public async Task<GetPokerTranAgentLstRp> GetPokerTranAgentLstAsync(GetPokerTranAgentLstRt pRt) {
            GetPokerTranAgentLstRp _rtn = new GetPokerTranAgentLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPokerTranAgentLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        //public async Task<GetPokerInsuranceRatioRp> GetPokerInsuranceRatioAsync(GetPokerInsuranceRatioRt pRt) {
        //    GetPokerInsuranceRatioRp _rtn = new GetPokerInsuranceRatioRp();
        //    using (var _client = CreateClient()) {
        //        try {
        //            _rtn = await _client.GetPokerInsuranceRatioAsync(pRt);
        //        } catch (Exception ex) {
        //            throw ex;
        //        }
        //    }
        //    return _rtn;
        //}


        //public async Task<GetPokerInsuranceTranRp> GetPokerInsuranceTranAsync(GetPokerInsuranceTranRt pRt) {
        //    GetPokerInsuranceTranRp _rtn = new GetPokerInsuranceTranRp();
        //    using (var _client = CreateClient()) {
        //        try {
        //            _rtn = await _client.GetPokerInsuranceTranAsync(pRt);
        //        } catch (Exception ex) {
        //            throw ex;
        //        }
        //    }
        //    return _rtn;
        //}



        public async Task<GetPokerTran_ByRowIDRp> GetPokerTran_ByRowIDAsync(GetPokerTran_ByRowIDRt pRt) {
            GetPokerTran_ByRowIDRp _rtn = new GetPokerTran_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPokerTran_ByRowIDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }



        public async Task<GetPokerTranCentreRequestRp> GetPokerTranCentreRequestAsync(GetPokerTranCentreRequestRt pRt) {
            GetPokerTranCentreRequestRp _rtn = new GetPokerTranCentreRequestRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPokerTranCentreRequestAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetPokerTranCentreRequestByRowIDRp> GetPokerTranCentreRequestByRowIDAsync(GetPokerTranCentreRequestByRowIDRt pRt) {
            GetPokerTranCentreRequestByRowIDRp _rtn = new GetPokerTranCentreRequestByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPokerTranCentreRequestByRowIDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetPokerTranRp> SetPokerTranAsync(SetPokerTranRt pRt) {
            SetPokerTranRp _rtn = new SetPokerTranRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetPokerTranAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetProcessPokerSettlementRp> SetProcessPokerSettlementAsync(SetProcessPokerSettlementRt pRt) {
            SetProcessPokerSettlementRp _rtn = new SetProcessPokerSettlementRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetProcessPokerSettlementAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }


        public SetProcessPokerSettlementRp SetProcessPokerSettlement(SetProcessPokerSettlementRt pRt) {
            SetProcessPokerSettlementRp _rtn = new SetProcessPokerSettlementRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetProcessPokerSettlement(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }


        public async Task<GetPokerSettlementTranRp> GetPokerSettlementTranAsync(GetPokerSettlementTranRt pRt) {
            GetPokerSettlementTranRp _rtn = new GetPokerSettlementTranRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPokerSettlementTranAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetPokerTranCentreResponse_ByRowIDRp> GetPokerTranCentreResponse_ByRowIDAsync(GetPokerTranCentreResponse_ByRowIDRt pRt) {
            GetPokerTranCentreResponse_ByRowIDRp _rtn = new GetPokerTranCentreResponse_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPokerTranCentreResponse_ByRowIDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<SetPokerTranCentreApprovalRp> SetPokerTranCentreApprovalAsync(SetPokerTranCentreApprovalRt pRt) {
            SetPokerTranCentreApprovalRp _rtn = new SetPokerTranCentreApprovalRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetPokerTranCentreApprovalAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GenPokerCommRateRp> GenPokerCommRateAsync(GenPokerCommRateRt pRt) {
            GenPokerCommRateRp _rtn = new GenPokerCommRateRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GenPokerCommRateAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GenPokerCommRateRp GenPokerCommRate(GenPokerCommRateRt pRt) {
            GenPokerCommRateRp _rtn = new GenPokerCommRateRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GenPokerCommRate(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetPokerCommSetRp> SetPokerCommSetAsync(SetPokerCommSetRt pRt) {
            SetPokerCommSetRp _rtn = new SetPokerCommSetRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetPokerCommSetAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        //public async Task<SetPokerInsuranceTranDtlRp> SetPokerInsuranceTranDtlAsync(SetPokerInsuranceTranDtlRt pRt) {
        //    SetPokerInsuranceTranDtlRp _rtn = new SetPokerInsuranceTranDtlRp();
        //    using (var _client = CreateClient()) {
        //        try {
        //            pRt.bMainCompNo = LoginInfo.wCompMainNo;
        //            _rtn = await _client.SetPokerInsuranceTranDtlAsync(pRt);
        //        } catch (Exception ex) {
        //            throw ex;
        //        }
        //    }
        //    return _rtn;
        //}


        public async Task<GetTableRp> GetTableAsync(GetTableRt pRt) {
            GetTableRp _rtn = new GetTableRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTableAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetTableRp GetTable(GetTableRt pRt) {
            GetTableRp _rtn = new GetTableRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetTable(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }


        public async Task<GetPokerChipAmtAndLeaveAmtTypeRp> GetPokerChipAmtAndLeaveAmtTypeAsync() {
            GetPokerChipAmtAndLeaveAmtTypeRp _rtn = new GetPokerChipAmtAndLeaveAmtTypeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPokerChipAmtAndLeaveAmtTypeAsync();
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetPokerTranAgentCapitalLstRp> GetPokerTranAgentCapitalLstAsync(GetPokerTranAgentCapitalLstRt pRt) {
            GetPokerTranAgentCapitalLstRp _rtn = new GetPokerTranAgentCapitalLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPokerTranAgentCapitalLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetPokerTranAgentCapitalLstRp GetPokerTranAgentCapitalLst(GetPokerTranAgentCapitalLstRt pRt) {
            GetPokerTranAgentCapitalLstRp _rtn = new GetPokerTranAgentCapitalLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPokerTranAgentCapitalLst(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetProcessPokerTranAgentRp> SetProcessPokerTranAgentAsync(SetProcessPokerTranAgentRt pRt) {
            SetProcessPokerTranAgentRp _rtn = new SetProcessPokerTranAgentRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetProcessPokerTranAgentAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetProcessPokerTranAgentRp SetProcessPokerTranAgent(SetProcessPokerTranAgentRt pRt) {
            SetProcessPokerTranAgentRp _rtn = new SetProcessPokerTranAgentRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.SetProcessPokerTranAgent(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }


        //public async Task<SetBaseRp> SetProcessPokerInsuranceTranDtlAsync(SetProcessPokerInsuranceTranDtlRt pRt) {
        //    SetBaseRp _rtn = new SetBaseRp();
        //    using (var _client = CreateClient()) {
        //        try {
        //            pRt.bMainCompNo = LoginInfo.wCompMainNo;
        //            _rtn = await _client.SetProcessPokerInsuranceTranDtlAsync(pRt);
        //        } catch (Exception ex) {
        //            throw ex;
        //        }
        //    }
        //    return _rtn;
        //}

        public async Task<GetPokerReserveLstRp> GetPokerReserveLstAsync(GetPokerReserveLstRt pRt) {
            GetPokerReserveLstRp _rtn = new GetPokerReserveLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPokerReserveLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetPokerReserveWithPokerNickNameRp> SetPokerReserveWithPokerNickNameAsync(SetPokerReserveWithPokerNickNameRt pRt) {
            SetPokerReserveWithPokerNickNameRp _rtn = new SetPokerReserveWithPokerNickNameRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetPokerReserveWithPokerNickNameAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetPokerAgentRollLstRp> GetPokerAgentRollLstAsync(GetPokerAgentRollLstRt pRt) {
            GetPokerAgentRollLstRp _rtn = new GetPokerAgentRollLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPokerAgentRollLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetPokerAgentRollLstRp GetPokerAgentRollLst(GetPokerAgentRollLstRt pRt) {
            GetPokerAgentRollLstRp _rtn = new GetPokerAgentRollLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPokerAgentRollLst(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }


        public async Task<GetPokerAgentRollDtl_ByRowIDRp> GetPokerAgentRollDtl_ByRowIDAsync(GetPokerAgentRollDtl_ByRowIDRt pRt) {
            GetPokerAgentRollDtl_ByRowIDRp _rtn = new GetPokerAgentRollDtl_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPokerAgentRollDtl_ByRowIDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetProcessPokerAgentRollRp> SetProcessPokerAgentRollAsync(SetProcessPokerAgentRollRt pRt) {
            SetProcessPokerAgentRollRp _rtn = new SetProcessPokerAgentRollRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetProcessPokerAgentRollAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetPokerCompanyLstRp GetPokerCompanyLst() {
            GetPokerCompanyLstRp _rtn = new GetPokerCompanyLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPokerCompanyLst();
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetPokerCommRateByAgentCodeInRp> GetPokerCommRateByAgentCodeInAsync(GetPokerCommRateByAgentCodeInRt pRt) {
            GetPokerCommRateByAgentCodeInRp _rtn = new GetPokerCommRateByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPokerCommRateByAgentCodeInAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetPokerCommRateByAgentCodeInRp GetPokerCommRateByAgentCodeIn(GetPokerCommRateByAgentCodeInRt pRt) {
            GetPokerCommRateByAgentCodeInRp _rtn = new GetPokerCommRateByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPokerCommRateByAgentCodeIn(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetPokerAgentRollSMSPreviewRp> GetPokerAgentRollSMSPreviewAsync(GetPokerAgentRollSMSPreviewRt pRt) {
            GetPokerAgentRollSMSPreviewRp _rtn = new GetPokerAgentRollSMSPreviewRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPokerAgentRollSMSPreviewAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetPokerAgentRollSendSMSResultRp> GetPokerAgentRollSendSMSResultAsync(GetPokerAgentRollSendSMSResultRt pRt) {
            GetPokerAgentRollSendSMSResultRp _rtn = new GetPokerAgentRollSendSMSResultRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPokerAgentRollSendSMSResultAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetPokerAgentRollRp> SetPokerAgentRollAsync(SetPokerAgentRollRt pRt) {
            SetPokerAgentRollRp _rtn = new SetPokerAgentRollRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetPokerAgentRollAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetPokerSettleItemSetRp> GetPokerSettleItemSetAsync(GetPokerSettleItemSetRt pRt) {
            GetPokerSettleItemSetRp _rtn = new GetPokerSettleItemSetRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPokerSettleItemSetAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetPokerSettleItemSetRp> SetPokerSettleItemSetAsync(SetPokerSettleItemSetRt pRt) {
            SetPokerSettleItemSetRp _rtn = new SetPokerSettleItemSetRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetPokerSettleItemSetAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentByCodeRp> GetAgentByCodeAsync(GetAgentByCodeRt pRt) {
            GetAgentByCodeRp _rtn = new GetAgentByCodeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentByCodeAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<OnlyMsgRp> SetPokerSettleItemSet_Special(SetPokerSettleItemSet_SpecialRt pRt) {
            var _rtn = new OnlyMsgRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetPokerSettleItemSet_SpecialAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetPokerAgentRollDtl_ByAgentCodeInRp GetPokerAgentRollDtl_ByAgentCodeIn(GetPokerAgentRollDtl_ByAgentCodeInRt pRt) {
            GetPokerAgentRollDtl_ByAgentCodeInRp _rtn = new GetPokerAgentRollDtl_ByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPokerAgentRollDtl_ByAgentCodeIn(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetPokerAgentRollManagementLstRp> GetPokerAgentRollManagementLstAsync(GetPokerAgentRollManagementLstRt pRt) {
            GetPokerAgentRollManagementLstRp _rtn = new GetPokerAgentRollManagementLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPokerAgentRollManagementLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetPokerLevelRp> GetPokerLevelAsync(GetPokerLevelRt pRt) {
            GetPokerLevelRp _rtn = new GetPokerLevelRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPokerLevelAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetPokerNewsRp> GetPokerNewsAsync(GetPokerNewsRt pRt) {
            GetPokerNewsRp _rtn = new GetPokerNewsRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPokerNewsAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetPokerNewsByRowIDRp> GetPokerNewsByRowIDAsync(GetPokerNewsByRowIDRt pRt) {
            GetPokerNewsByRowIDRp _rtn = new GetPokerNewsByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPokerNewsByRowIDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetPokerNewsContentRp> GetPokerNewsContentAsync(GetPokerNewsContentRt pRt) {
            GetPokerNewsContentRp _rtn = new GetPokerNewsContentRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPokerNewsContentAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetPokerNewsContentByRowIDRp> GetPokerNewsContentByRowIDAsync(GetPokerNewsContentByRowIDRt pRt) {
            GetPokerNewsContentByRowIDRp _rtn = new GetPokerNewsContentByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPokerNewsContentByRowIDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetPokerNewsGroupRp> GetPokerNewsGroupAsync(GetPokerNewsGroupRt pRt) {
            GetPokerNewsGroupRp _rtn = new GetPokerNewsGroupRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPokerNewsGroupAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetPokerNewsGroupRp GetPokerNewsGroup(GetPokerNewsGroupRt pRt) {
            GetPokerNewsGroupRp _rtn = new GetPokerNewsGroupRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPokerNewsGroup(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetProcessPokerNewsRp> SetProcessPokerNewsAsync(SetProcessPokerNewsRt pRt) {
            SetProcessPokerNewsRp _rtn = new SetProcessPokerNewsRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetProcessPokerNewsAsync(pRt);

                } catch (Exception ex) {

                    throw ex;
                }
            }
            return _rtn;
        }

        public GetPokerAgentRp GetPokerAgent(GetPokerAgentRt pRt) {
            GetPokerAgentRp _rtn = new GetPokerAgentRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPokerAgent(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetPokerAgentRp> GetPokerAgentAsync(GetPokerAgentRt pRt) {
            GetPokerAgentRp _rtn = new GetPokerAgentRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPokerAgentAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetPokerAgentRp SetPokerAgent(SetPokerAgentRt pRt) {
            SetPokerAgentRp _rtn = new SetPokerAgentRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.SetPokerAgent(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetPokerAgentRp> SetPokerAgentAsync(SetPokerAgentRt pRt) {
            SetPokerAgentRp _rtn = new SetPokerAgentRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetPokerAgentAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetPokerTranLstWithProvisionalRp> GetPokerTranLstWithProvisionalAsync(GetPokerTranLstWithProvisionalRt pRt) {
            GetPokerTranLstWithProvisionalRp _rtn = new GetPokerTranLstWithProvisionalRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPokerTranLstWithProvisionalAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetPokerTranLstWithProvisionalRp GetPokerTranLstWithProvisional(GetPokerTranLstWithProvisionalRt pRt) {
            GetPokerTranLstWithProvisionalRp _rtn = new GetPokerTranLstWithProvisionalRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPokerTranLstWithProvisional(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetPokerBetLimitSetByRowIDRp> GetPokerBetLimitSetByRowIDAsync(GetPokerBetLimitSetByRowIDRt pRt) {
            GetPokerBetLimitSetByRowIDRp _rtn = new GetPokerBetLimitSetByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPokerBetLimitSetByRowIDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetPokerBetLimitSetByRowIDRp GetPokerBetLimitSetByRowID(GetPokerBetLimitSetByRowIDRt pRt) {
            GetPokerBetLimitSetByRowIDRp _rtn = new GetPokerBetLimitSetByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPokerBetLimitSetByRowID(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }


        public async Task<GetPokerTranAgentLstWithProvisionalbyFilterRp> GetPokerTranAgentLstWithProvisionalbyFilterAsync(GetPokerTranAgentLstWithProvisionalbyFilterRt pRt) {
            GetPokerTranAgentLstWithProvisionalbyFilterRp _rtn = new GetPokerTranAgentLstWithProvisionalbyFilterRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPokerTranAgentLstWithProvisionalbyFilterAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetPokerTranAgentLstWithProvisionalbyFilterRp GetPokerTranAgentLstWithProvisionalbyFilter(GetPokerTranAgentLstWithProvisionalbyFilterRt pRt) {
            GetPokerTranAgentLstWithProvisionalbyFilterRp _rtn = new GetPokerTranAgentLstWithProvisionalbyFilterRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPokerTranAgentLstWithProvisionalbyFilter(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetPokerProvisionalAgentRp> SetPokerProvisionalAgentAsync(SetPokerProvisionalAgentRt pRt) {
            SetPokerProvisionalAgentRp _rtn = new SetPokerProvisionalAgentRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetPokerProvisionalAgentAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }


        public async Task<GetPokerTranAgentLstForPlaceV2Rp> GetPokerTranAgentLstForPlaceV2Async(GetPokerTranAgentLstForPlaceV2Rt pRt) {
            GetPokerTranAgentLstForPlaceV2Rp _rtn = new GetPokerTranAgentLstForPlaceV2Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPokerTranAgentLstForPlaceV2Async(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetPokerCardCodeRp> GetPokerCardCodeAsync(GetPokerCardCodeRt pRt) {
            GetPokerCardCodeRp _rtn = new GetPokerCardCodeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPokerCardCodeAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetPokerCardCodeRp GetPokerCardCode(GetPokerCardCodeRt pRt) {
            GetPokerCardCodeRp _rtn = new GetPokerCardCodeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPokerCardCode(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetPitTranCustList_PokerRp> GetPitTranCustList_PokerAsync(GetPitTranCustList_PokerRt pRt) {
            GetPitTranCustList_PokerRp _rtn = new GetPitTranCustList_PokerRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPitTranCustList_PokerAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }


        public GetPitTranCustList_PokerRp GetPitTranCustList_Poker(GetPitTranCustList_PokerRt pRt) {
            GetPitTranCustList_PokerRp _rtn = new GetPitTranCustList_PokerRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPitTranCustList_Poker(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetPokerRollingCentreResponseRp> SetPokerRollingCentreResponseAsync(SetPokerRollingCentreResponseRt pRt) {
            SetPokerRollingCentreResponseRp _rtn = new SetPokerRollingCentreResponseRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetPokerRollingCentreResponseAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }


    }
}
