using RollsMary.Data.Infos.Poker;
using RollsMary.Data.RequestModels.Poker;
using RollsMary.Wcf.Interfaces;
using RollsMary.Wcf.ResponseModels.Poker;
using System;
using System.Linq;
using System.ServiceModel;



namespace RollsMary.Wcf.Services {


    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public class PokerService : IPokerService {


        public GetPokerTranLstRp GetPokerTranLst(GetPokerTranLstRt pRt) {
            GetPokerTranLstRp _rp = new GetPokerTranLstRp();
            string _msg = string.Empty;
            try {
                PokerInfo _info = new PokerInfo();
                _rp.wLst = _info.GetPokerTranLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }


        public GetPokerTran_ByRowIDRp GetPokerTran_ByRowID(GetPokerTran_ByRowIDRt pRt) {
            GetPokerTran_ByRowIDRp _rp = new GetPokerTran_ByRowIDRp();
            string _msg = string.Empty;
            try {
                PokerInfo _info = new PokerInfo();
                _rp.wLst = _info.GetPokerTran_ByRowID(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }



        public GetPokerCardCodeRp GetPokerCardCode(GetPokerCardCodeRt pRt) {
            GetPokerCardCodeRp _rp = new GetPokerCardCodeRp();
            string _msg = string.Empty;
            try {
                PokerInfo _info = new PokerInfo();
                _rp.Result = _info.GetPokerCardCode(pRt, ref _msg);

                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.Result = null;
            }

            return _rp;
        }


        //public GetPokerInsuranceTranDtl_byInsRIDRp GetPokerInsuranceTranDtl_byInsRID(GetPokerInsuranceTranDtl_byInsRIDRt pRt) {
        //    GetPokerInsuranceTranDtl_byInsRIDRp _rp = new GetPokerInsuranceTranDtl_byInsRIDRp();
        //    string _msg = string.Empty;
        //    try {
        //        PokerInfo _info = new PokerInfo();
        //        _rp.wLst = _info.GetPokerInsuranceTranDtl_byInsRID(pRt, ref _msg);
        //        _rp.msg = _msg;
        //    } catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //        _rp.wLst = null;
        //    }


        //    return _rp;
        //}

        //public GetPokerInsuranceTranDtlRp GetPokerInsuranceTranDtl(GetPokerInsuranceTranDtlRt pRt) {
        //    GetPokerInsuranceTranDtlRp _rp = new GetPokerInsuranceTranDtlRp();
        //    string _msg = string.Empty;
        //    try {
        //        PokerInfo _info = new PokerInfo();
        //        _rp.wResult = _info.GetPokerInsuranceTranDtl(pRt, ref _msg);
        //        _rp.msg = _msg;
        //    } catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //        _rp.wResult = null;
        //    }


        //    return _rp;
        //}

        public GetTableRp GetTable(GetTableRt pRt) {
            GetTableRp _rp = new GetTableRp();
            string _msg = string.Empty;
            try {
                PokerInfo _info = new PokerInfo();
                _rp.wLst = _info.GetTable(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }


        public GetPokerTranAgentLstRp GetPokerTranAgentLst(GetPokerTranAgentLstRt pRt) {
            GetPokerTranAgentLstRp _rp = new GetPokerTranAgentLstRp();
            string _msg = string.Empty;
            try {
                PokerInfo _info = new PokerInfo();
                _rp.wLst = _info.GetPokerTranAgentLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetPokerTranAgentLstbyFilterRp GetPokerTranAgentLstbyFilter(GetPokerTranAgentLstbyFilterRt pRt) {
            GetPokerTranAgentLstbyFilterRp _rp = new GetPokerTranAgentLstbyFilterRp();
            string _msg = string.Empty;
            try {
                PokerInfo _info = new PokerInfo();
                _rp.wLst = _info.GetPokerTranAgentLstbyFilter(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        //public GenPokerInsuranceRatioLstRp GenPokerInsuranceRatioLst(GenPokerInsuranceRatioLstRt pRt) {
        //    GenPokerInsuranceRatioLstRp _rp = new GenPokerInsuranceRatioLstRp();
        //    string _msg = string.Empty;
        //    try {
        //        PokerInfo _info = new PokerInfo();
        //        _rp.wLst = _info.GenPokerInsuranceRatioLst(pRt, ref _msg);
        //        _rp.wRecordCount = _rp.wLst.Count();
        //        _rp.msg = _msg;
        //    } catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //        _rp.wLst = null;
        //    }

        //    return _rp;
        //}



        public GetPokerSettlementTranRp GetPokerSettlementTran(GetPokerSettlementTranRt pRt) {
            GetPokerSettlementTranRp _rp = new GetPokerSettlementTranRp();
            string _msg = string.Empty;
            try {
                PokerInfo _info = new PokerInfo();
                _rp.wLst = _info.GetPokerSettlementTran(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }


        //public GetPokerTranDtlRp GetPokerTranDtl(long pPokerTranRID) {

        //    GetPokerTranDtlRp _rp = new GetPokerTranDtlRp();

        //    List<GetPokerTranAgentLstResult> PokerTranAgentLst;
        //    List<GetPokerInsuranceTranResult> PokerInsuranceTranLst;
        //    List<GetPokerInsuranceRatioResult> PokerInsuranceRatioLst;


        //    string _msg = string.Empty;
        //    try {
        //        PokerInfo _info = new PokerInfo();
        //        PokerInsuranceRatioLst = _info.GetPokerInsuranceRatio(new GetPokerInsuranceRatioRt { pPokerTranRID = pPokerTranRID }, ref _msg);

        //        _rp.msg = _msg;
        //    } catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //        //  _rp.wResult = null;
        //    }

        //    return _rp;
        //}


        //public GetPokerInsuranceTranRp GetPokerInsuranceTran(GetPokerInsuranceTranRt pRt) {
        //    GetPokerInsuranceTranRp _rp = new GetPokerInsuranceTranRp();
        //    string _msg = string.Empty;
        //    try {
        //        PokerInfo _info = new PokerInfo();
        //        _rp.wLst = _info.GetPokerInsuranceTran(pRt, ref _msg);
        //        _rp.msg = _msg;
        //    } catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //        _rp.wLst = null;
        //    }

        //    return _rp;
        //}


        //public GetPokerInsuranceRatioRp GetPokerInsuranceRatio(GetPokerInsuranceRatioRt pRt) {
        //    GetPokerInsuranceRatioRp _rp = new GetPokerInsuranceRatioRp();
        //    string _msg = string.Empty;
        //    try {
        //        PokerInfo _info = new PokerInfo();
        //        _rp.wLst = _info.GetPokerInsuranceRatio(pRt, ref _msg);
        //        _rp.msg = _msg;
        //    } catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //        _rp.wLst = null;
        //    }

        //    return _rp;
        //}





        //public GetPokerInsuranceTran_ByInsTranRIDRp GetPokerInsuranceTran_ByInsTranRID(GetPokerInsuranceTran_ByInsTranRIDRt pRt) {
        //    GetPokerInsuranceTran_ByInsTranRIDRp _rp = new GetPokerInsuranceTran_ByInsTranRIDRp();
        //    string _msg = string.Empty;
        //    try {
        //        PokerInfo _info = new PokerInfo();
        //        _rp.wResult = _info.GetPokerInsuranceTran_ByInsTranRID(pRt, ref _msg);
        //        _rp.msg = _msg;
        //    } catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //        _rp.wResult = null;
        //    }

        //    return _rp;
        //}


        public SetProcessPokerAddCapitalRequestRp SetProcessPokerAddCapitalRequest(SetProcessPokerAddCapitalRequestRt pRt) {
            SetProcessPokerAddCapitalRequestRp _rp = new SetProcessPokerAddCapitalRequestRp();
            int? _errCode = 0;
            string _msg = String.Empty;

            try {
                PokerInfo _info = new PokerInfo();
                _info.SetProcessPokerAddCapitalRequest(pRt, ref _errCode, ref _msg);
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }



        //public SetPokerInsuranceTranRp SetPokerInsuranceTran(SetPokerInsuranceTranRt pRt) {
        //    SetPokerInsuranceTranRp _rp = new SetPokerInsuranceTranRp();
        //    int? _errCode = 0;
        //    string _msg = String.Empty;

        //    try {
        //        PokerInfo _info = new PokerInfo();
        //        _info.SetPokerInsuranceTran(pRt, ref _errCode, ref _msg);
        //        _rp.ErrCode = _errCode;
        //        _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
        //    } catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //    }

        //    return _rp;
        //}


        public SetPokerTranRp SetPokerTran(SetPokerTranRt pRt) {
            SetPokerTranRp _rp = new SetPokerTranRp();
            int? _errCode = 0;
            string _msg = String.Empty;

            try {
                PokerInfo _info = new PokerInfo();
                _info.SetPokerTran(pRt, ref _errCode, ref _msg);
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }



        public SetProcessPokerTranRp SetProcessPokerTran(SetProcessPokerTranRt pRt) {
            SetProcessPokerTranRp _rp = new SetProcessPokerTranRp();
            int? _errCode = 0;
            string _msg = String.Empty;

            try {
                PokerInfo _info = new PokerInfo();
                _info.SetProcessPokerTran(pRt, ref _errCode, ref _msg);
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }









        //public SetPokerInsuranceRatioRp SetPokerInsuranceRatio(SetPokerInsuranceRatioRt pRt) {
        //    SetPokerInsuranceRatioRp _rp = new SetPokerInsuranceRatioRp();
        //    int? _errCode = 0;
        //    string _msg = String.Empty;

        //    try {
        //        PokerInfo _info = new PokerInfo();
        //        _info.SetPokerInsuranceRatio(pRt, ref _errCode, ref _msg);
        //        _rp.ErrCode = _errCode;
        //        _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
        //    } catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //    }

        //    return _rp;
        //}

        public GetPokerTranCentreRequestRp GetPokerTranCentreRequest(GetPokerTranCentreRequestRt pRt) {
            GetPokerTranCentreRequestRp _rp = new GetPokerTranCentreRequestRp();
            string _msg = string.Empty;
            try {
                PokerInfo _info = new PokerInfo();
                _rp.wLst = _info.GetPokerTranCentreRequest(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst?.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetPokerTranCentreRequestByRowIDRp GetPokerTranCentreRequestByRowID(GetPokerTranCentreRequestByRowIDRt pRt) {
            GetPokerTranCentreRequestByRowIDRp _rp = new GetPokerTranCentreRequestByRowIDRp();
            string _msg = string.Empty;
            try {
                PokerInfo _info = new PokerInfo();
                _rp.wLst = _info.GetPokerTranCentreRequestByRowID(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst?.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetProcessPokerSettlementRp SetProcessPokerSettlement(SetProcessPokerSettlementRt pRt) {
            SetProcessPokerSettlementRp _rp = new SetProcessPokerSettlementRp();
            int? _errCode = 0;
            string _msg = String.Empty;

            try {
                PokerInfo _info = new PokerInfo();
                _info.SetProcessPokerSettlement(pRt, ref _errCode, ref _msg);
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public GetPokerTranCentreResponse_ByRowIDRp GetPokerTranCentreResponse_ByRowID(GetPokerTranCentreResponse_ByRowIDRt pRt) {
            GetPokerTranCentreResponse_ByRowIDRp _rp = new GetPokerTranCentreResponse_ByRowIDRp();
            try {
                PokerInfo _info = new PokerInfo();
                _rp.wLst = _info.GetPokerTranCentreResponse_ByRowID(pRt);
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.wLst = null;
            }
            return _rp;
        }
        public SetPokerTranCentreApprovalRp SetPokerTranCentreApproval(SetPokerTranCentreApprovalRt pRt) {
            SetPokerTranCentreApprovalRp _rp = new SetPokerTranCentreApprovalRp();
            int? _errCode = 0;
            string _msg = String.Empty;

            try {
                PokerInfo _info = new PokerInfo();
                _info.SetPokerTranCentreApproval(pRt, ref _errCode, ref _msg);
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public GenPokerCommRateRp GenPokerCommRate(GenPokerCommRateRt pRt) {
            GenPokerCommRateRp _rp = new GenPokerCommRateRp();
            try {
                PokerInfo _info = new PokerInfo();
                _rp.wLst = _info.GenPokerCommRate(pRt);
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetPokerCommSetRp SetPokerCommSet(SetPokerCommSetRt pRt) {
            SetPokerCommSetRp _rp = new SetPokerCommSetRp();
            int? _errCode = 0;
            string _msg = String.Empty;

            try {
                PokerInfo _info = new PokerInfo();
                _info.SetPokerCommSet(pRt, ref _errCode, ref _msg);
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        //public SetPokerInsuranceTranDtlRp SetPokerInsuranceTranDtl(SetPokerInsuranceTranDtlRt pRt) {
        //    SetPokerInsuranceTranDtlRp _rp = new SetPokerInsuranceTranDtlRp();
        //    int? _errCode = 0;
        //    string _msg = String.Empty;

        //    try {
        //        PokerInfo _info = new PokerInfo();
        //        _info.SetPokerInsuranceTranDtl(pRt, ref _errCode, ref _msg);
        //        _rp.ErrCode = _errCode;
        //        _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
        //    } catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //    }

        //    return _rp;
        //}

        //public SetBaseRp SetProcessPokerInsuranceTranDtl(SetProcessPokerInsuranceTranDtlRt pRt) {
        //    SetBaseRp _rp = new SetBaseRp();
        //    int? _errCode = 0;
        //    string _msg = String.Empty;

        //    try {
        //        PokerInfo _info = new PokerInfo();
        //        _info.SetProcessPokerInsuranceTranDtl(pRt, ref _errCode, ref _msg);
        //        _rp.ErrCode = _errCode;
        //        _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
        //    } catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //    }

        //    return _rp;
        //}

        public GetPokerChipAmtAndLeaveAmtTypeRp GetPokerChipAmtAndLeaveAmtType() {
            GetPokerChipAmtAndLeaveAmtTypeRp _rp = new GetPokerChipAmtAndLeaveAmtTypeRp();
            string _msg = string.Empty;
            try {
                PokerInfo _info = new PokerInfo();
                _rp.wLst = _info.GetPokerChipAmtAndLeaveAmtType(ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetPokerTranAgentCapitalLstRp GetPokerTranAgentCapitalLst(GetPokerTranAgentCapitalLstRt pRt) {
            GetPokerTranAgentCapitalLstRp _rp = new GetPokerTranAgentCapitalLstRp();
            string _msg = string.Empty;
            try {
                PokerInfo _info = new PokerInfo();
                _rp.wLst = _info.GetPokerTranAgentCapitalLst(pRt, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetProcessPokerTranAgentRp SetProcessPokerTranAgent(SetProcessPokerTranAgentRt pRt) {
            SetProcessPokerTranAgentRp _rp = new SetProcessPokerTranAgentRp();
            int? _errCode = 0;
            string _msg = String.Empty;

            try {
                PokerInfo _info = new PokerInfo();
                _info.SetProcessPokerTranAgent(pRt, ref _errCode, ref _msg);
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public GetPokerReserveLstRp GetPokerReserveLst(GetPokerReserveLstRt pRt) {
            GetPokerReserveLstRp _rp = new GetPokerReserveLstRp();
            string _msg = string.Empty;
            try {
                PokerInfo _info = new PokerInfo();
                _rp.wLst = _info.GetPokerReserveLst(pRt);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetPokerReserveWithPokerNickNameRp SetPokerReserveWithPokerNickName(SetPokerReserveWithPokerNickNameRt pRt) {
            SetPokerReserveWithPokerNickNameRp _rp = new SetPokerReserveWithPokerNickNameRp();
            int? _errCode = 0;
            string _msg = String.Empty;

            try {
                PokerInfo _info = new PokerInfo();
                _info.SetPokerReserveWithPokerNickName(pRt, ref _errCode, ref _msg);
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public GetPokerAgentRollLstRp GetPokerAgentRollLst(GetPokerAgentRollLstRt pRt) {
            GetPokerAgentRollLstRp _rp = new GetPokerAgentRollLstRp();
            string _msg = string.Empty;
            try {
                PokerInfo _info = new PokerInfo();
                _rp.wResult = _info.GetPokerAgentRollLst(pRt, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
            }


            return _rp;
        }

        public GetPokerAgentRollDtl_ByRowIDRp GetPokerAgentRollDtl_ByRowID(GetPokerAgentRollDtl_ByRowIDRt pRt) {
            GetPokerAgentRollDtl_ByRowIDRp _rp = new GetPokerAgentRollDtl_ByRowIDRp();
            string _msg = string.Empty;
            try {
                PokerInfo _info = new PokerInfo();
                _rp.wResult = _info.GetPokerAgentRollDtl_ByRowID(pRt, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
            }


            return _rp;
        }

        public SetProcessPokerAgentRollRp SetProcessPokerAgentRoll(SetProcessPokerAgentRollRt pRt) {
            SetProcessPokerAgentRollRp _rp = new SetProcessPokerAgentRollRp();
            int? _errCode = 0;
            string _msg = string.Empty;
            try {
                PokerInfo _info = new PokerInfo();
                _info.SetProcessPokerAgentRoll(pRt, ref _errCode, ref _msg);
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }


            return _rp;
        }

        public GetPokerCompanyLstRp GetPokerCompanyLst() {
            GetPokerCompanyLstRp _rp = new GetPokerCompanyLstRp();

            string _msg = String.Empty;

            try {
                PokerInfo _info = new PokerInfo();
                _rp.wLst = _info.GetPokerCompanyLst(ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetPokerCommRateByAgentCodeInRp GetPokerCommRateByAgentCodeIn(GetPokerCommRateByAgentCodeInRt pRt) {
            GetPokerCommRateByAgentCodeInRp _rp = new GetPokerCommRateByAgentCodeInRp();
            try {
                PokerInfo _info = new PokerInfo();
                _rp.wLst = _info.GetPokerCommRateByAgentCodeIn(pRt);
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetPokerAgentRollSMSPreviewRp GetPokerAgentRollSMSPreview(GetPokerAgentRollSMSPreviewRt pRt) {
            GetPokerAgentRollSMSPreviewRp _rp = new GetPokerAgentRollSMSPreviewRp();
            string _msg = String.Empty;
            try {
                PokerInfo _info = new PokerInfo();
                _rp.wResult = _info.GetPokerAgentRollSMSPreview(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");

            }
            return _rp;
        }

        public GetPokerAgentRollSendSMSResultRp GetPokerAgentRollSendSMSResult(GetPokerAgentRollSendSMSResultRt pRt) {
            GetPokerAgentRollSendSMSResultRp _rp = new GetPokerAgentRollSendSMSResultRp();
            string _msg = String.Empty;
            try {
                PokerInfo _info = new PokerInfo();
                _rp.wResult = _info.GetPokerAgentRollSendSMSResult(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");

            }
            return _rp;
        }

        public SetPokerAgentRollRp SetPokerAgentRoll(SetPokerAgentRollRt pRt) {
            SetPokerAgentRollRp _rp = new SetPokerAgentRollRp();
            int? _errCode = 0;
            string _msg = String.Empty;

            try {
                PokerInfo _info = new PokerInfo();
                _info.SetPokerAgentRoll(pRt, ref _errCode, ref _msg);
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }


        public GetPokerSettleItemSetRp GetPokerSettleItemSet(GetPokerSettleItemSetRt pRt) {
            GetPokerSettleItemSetRp _rp = new GetPokerSettleItemSetRp();
            string _msg = string.Empty;
            try {
                PokerInfo _info = new PokerInfo();
                _rp.wLst = _info.GetPokerSettleItemSet(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst?.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetPokerSettleItemSetRp SetPokerSettleItemSet(SetPokerSettleItemSetRt pRt) {
            SetPokerSettleItemSetRp _rp = new SetPokerSettleItemSetRp();

            int? _ErrCode = 0;
            string _msg = String.Empty;
            long? _RecRowID = 0;
            try {
                PokerInfo _info = new PokerInfo();
                _rp.wLst = _info.SetPokerSettleItemSet(pRt, ref _RecRowID, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetAgentByCodeRp GetAgentByCode(GetAgentByCodeRt pRt) {
            GetAgentByCodeRp _rp = new GetAgentByCodeRp();
            string _msg = string.Empty;
            try {
                PokerInfo _info = new PokerInfo();
                _rp.wLst = _info.GetAgentByCode(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst?.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public ResponseModels.OnlyMsgRp SetPokerSettleItemSet_Special(SetPokerSettleItemSet_SpecialRt pRt) {
            string _msg = String.Empty;
            var _rtn = new ResponseModels.OnlyMsgRp();
            try {
                PokerInfo _info = new PokerInfo();
                _info.SetPokerSettleItemSet_Special(pRt, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rtn;
        }

        public GetPokerAgentRollDtl_ByAgentCodeInRp GetPokerAgentRollDtl_ByAgentCodeIn(GetPokerAgentRollDtl_ByAgentCodeInRt pRt) {
            GetPokerAgentRollDtl_ByAgentCodeInRp _rp = new GetPokerAgentRollDtl_ByAgentCodeInRp();
            string _msg = string.Empty;
            try {
                PokerInfo _info = new PokerInfo();
                _rp.wResult = _info.GetPokerAgentRollDtl_ByAgentCodeIn(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wResult?.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
            }

            return _rp;
        }

        public GetPokerAgentRollManagementLstRp GetPokerAgentRollManagementLst(GetPokerAgentRollManagementLstRt pRt) {
            GetPokerAgentRollManagementLstRp _rp = new GetPokerAgentRollManagementLstRp();
            string _msg = string.Empty;
            try {
                PokerInfo _info = new PokerInfo();
                _rp.wLst = _info.GetPokerAgentRollManagementLst(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst?.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetPokerLevelRp GetPokerLevel(GetPokerLevelRt pRt) {
            GetPokerLevelRp _rp = new GetPokerLevelRp();
            string _msg = string.Empty;
            try {
                PokerInfo _info = new PokerInfo();
                _rp.wLst = _info.GetPokerLevel(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst?.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetPokerNewsRp GetPokerNews(GetPokerNewsRt pRt) {
            GetPokerNewsRp _rp = new GetPokerNewsRp();
            string _msg = string.Empty;
            try {
                PokerInfo _info = new PokerInfo();
                _rp.wLst = _info.GetPokerNews(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetPokerNewsByRowIDRp GetPokerNewsByRowID(GetPokerNewsByRowIDRt pRt) {
            GetPokerNewsByRowIDRp _rp = new GetPokerNewsByRowIDRp();
            string _msg = string.Empty;
            try {
                PokerInfo _info = new PokerInfo();
                _rp.wLst = _info.GetPokerNewsByRowID(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetPokerNewsContentRp GetPokerNewsContent(GetPokerNewsContentRt pRt) {
            GetPokerNewsContentRp _rp = new GetPokerNewsContentRp();
            string _msg = string.Empty;
            try {
                PokerInfo _info = new PokerInfo();
                _rp.wLst = _info.GetPokerNewsContent(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetPokerNewsContentByRowIDRp GetPokerNewsContentByRowID(GetPokerNewsContentByRowIDRt pRt) {
            GetPokerNewsContentByRowIDRp _rp = new GetPokerNewsContentByRowIDRp();
            string _msg = string.Empty;
            try {
                PokerInfo _info = new PokerInfo();
                _rp.wLst = _info.GetPokerNewsContentByRowID(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetPokerNewsGroupRp GetPokerNewsGroup(GetPokerNewsGroupRt pRt) {
            GetPokerNewsGroupRp _rp = new GetPokerNewsGroupRp();
            string _msg = string.Empty;
            try {
                PokerInfo _info = new PokerInfo();
                _rp.wLst = _info.GetPokerNewsGroup(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetProcessPokerNewsRp SetProcessPokerNews(SetProcessPokerNewsRt pRt) {
            SetProcessPokerNewsRp _rp = new SetProcessPokerNewsRp();
            int? _ErrCode = 0;
            string _msg = string.Empty;
            try {
                PokerInfo _info = new PokerInfo();

                _rp.wResult = _info.SetProcessPokerNews(pRt, ref _ErrCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
            }
            return _rp;
        }

        public GetPokerAgentRp GetPokerAgent(GetPokerAgentRt pRt) {
            GetPokerAgentRp _rp = new GetPokerAgentRp();
            string _msg = string.Empty;
            try {
                PokerInfo _info = new PokerInfo();
                _rp.wLst = _info.GetPokerAgent(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetPokerAgentRp SetPokerAgent(SetPokerAgentRt pRt) {
            SetPokerAgentRp _rp = new SetPokerAgentRp();
            int? _errCode = 0;
            string _msg = String.Empty;

            try {
                PokerInfo _info = new PokerInfo();
                _info.SetPokerAgent(pRt, ref _errCode, ref _msg);
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }


        public GetPokerTranLstWithProvisionalRp GetPokerTranLstWithProvisional(GetPokerTranLstWithProvisionalRt pRt) {
            GetPokerTranLstWithProvisionalRp _rp = new GetPokerTranLstWithProvisionalRp();
            string _msg = string.Empty;
            try {
                PokerInfo _info = new PokerInfo();
                _rp.wLst = _info.GetPokerTranLstWithProvisional(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetPokerBetLimitSetByRowIDRp GetPokerBetLimitSetByRowID(GetPokerBetLimitSetByRowIDRt pRt) {
            GetPokerBetLimitSetByRowIDRp _rp = new GetPokerBetLimitSetByRowIDRp();
            string _msg = string.Empty;
            try {
                PokerInfo _info = new PokerInfo();
                _rp.wLst = _info.GetPokerBetLimitSetByRowID(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetPokerTranAgentLstWithProvisionalbyFilterRp GetPokerTranAgentLstWithProvisionalbyFilter(GetPokerTranAgentLstWithProvisionalbyFilterRt pRt) {
            GetPokerTranAgentLstWithProvisionalbyFilterRp _rp = new GetPokerTranAgentLstWithProvisionalbyFilterRp();
            string _msg = string.Empty;
            try {
                PokerInfo _info = new PokerInfo();
                _rp.wLst = _info.GetPokerTranAgentLstWithProvisionalbyFilter(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetPokerProvisionalAgentRp SetPokerProvisionalAgent(SetPokerProvisionalAgentRt pRt) {
            SetPokerProvisionalAgentRp _rp = new SetPokerProvisionalAgentRp();
            int? _errCode = 0;
            string _msg = String.Empty;

            try {
                PokerInfo _info = new PokerInfo();
                _info.SetPokerProvisionalAgent(pRt, ref _errCode, ref _msg);
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public GetPokerTranAgentLstForPlaceV2Rp GetPokerTranAgentLstForPlaceV2(GetPokerTranAgentLstForPlaceV2Rt pRt) {
            GetPokerTranAgentLstForPlaceV2Rp _rp = new GetPokerTranAgentLstForPlaceV2Rp();
            string _msg = string.Empty;
            try {
                PokerInfo _info = new PokerInfo();
                _rp.wLst = _info.GetPokerTranAgentLstForPlaceV2(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }



        public GetPitTranCustList_PokerRp GetPitTranCustList_Poker(GetPitTranCustList_PokerRt pRt) {
            GetPitTranCustList_PokerRp _rp = new GetPitTranCustList_PokerRp();
            string _msg = string.Empty;
            try {
                PokerInfo _info = new PokerInfo();
                _rp.wLst = _info.GetPitTranCustList_Poker(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetPokerRollingCentreResponseRp SetPokerRollingCentreResponse(SetPokerRollingCentreResponseRt pRt) {
            SetPokerRollingCentreResponseRp _rp = new SetPokerRollingCentreResponseRp();
            int? _errCode = 0;
            string _msg = String.Empty;

            try {
                PokerInfo _info = new PokerInfo();
                _info.SetPokerRollingCentreResponse(pRt, ref _errCode, ref _msg);
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }
    }
}
