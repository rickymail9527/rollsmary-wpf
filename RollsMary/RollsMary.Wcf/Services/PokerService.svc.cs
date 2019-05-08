using RollsMary.Data.DataContext;
using RollsMary.Data.Infos.Poker;
using RollsMary.Data.RequestModels.Poker;
using RollsMary.Wcf.Interfaces;
using RollsMary.Wcf.ResponseModels.Poker;
using System;
using System.Collections.Generic;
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






        public GetPokerInsuranceTranDtlRp GetPokerInsuranceTranDtl(GetPokerInsuranceTranDtlRt pRt) {
            GetPokerInsuranceTranDtlRp _rp = new GetPokerInsuranceTranDtlRp();
            string _msg = string.Empty;
            try {
                PokerInfo _info = new PokerInfo();
                _rp.wResult = _info.GetPokerInsuranceTranDtl(pRt, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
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

        public GenPokerInsuranceRatioLstRp GenPokerInsuranceRatioLst(GenPokerInsuranceRatioLstRt pRt) {
            GenPokerInsuranceRatioLstRp _rp = new GenPokerInsuranceRatioLstRp();
            string _msg = string.Empty;
            try {
                PokerInfo _info = new PokerInfo();
                _rp.wLst = _info.GenPokerInsuranceRatioLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }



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


        public GetPokerTranDtlRp GetPokerTranDtl(long pPokerTranRID) {

            GetPokerTranDtlRp _rp = new GetPokerTranDtlRp();

            List<GetPokerTranAgentLstResult> PokerTranAgentLst;
            List<GetPokerInsuranceTranResult> PokerInsuranceTranLst;
            List<GetPokerInsuranceRatioResult> PokerInsuranceRatioLst;


            string _msg = string.Empty;
            try {
                PokerInfo _info = new PokerInfo();
                PokerInsuranceRatioLst = _info.GetPokerInsuranceRatio(new GetPokerInsuranceRatioRt { pPokerTranRID = pPokerTranRID }, ref _msg);

                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                //  _rp.wResult = null;
            }

            return _rp;
        }


        public GetPokerInsuranceTranRp GetPokerInsuranceTran(GetPokerInsuranceTranRt pRt) {
            GetPokerInsuranceTranRp _rp = new GetPokerInsuranceTranRp();
            string _msg = string.Empty;
            try {
                PokerInfo _info = new PokerInfo();
                _rp.wLst = _info.GetPokerInsuranceTran(pRt, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }


        public GetPokerInsuranceRatioRp GetPokerInsuranceRatio(GetPokerInsuranceRatioRt pRt) {
            GetPokerInsuranceRatioRp _rp = new GetPokerInsuranceRatioRp();
            string _msg = string.Empty;
            try {
                PokerInfo _info = new PokerInfo();
                _rp.wLst = _info.GetPokerInsuranceRatio(pRt, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }





        public GetPokerInsuranceTran_ByInsTranRIDRp GetPokerInsuranceTran_ByInsTranRID(GetPokerInsuranceTran_ByInsTranRIDRt pRt) {
            GetPokerInsuranceTran_ByInsTranRIDRp _rp = new GetPokerInsuranceTran_ByInsTranRIDRp();
            string _msg = string.Empty;
            try {
                PokerInfo _info = new PokerInfo();
                _rp.wResult = _info.GetPokerInsuranceTran_ByInsTranRID(pRt, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
            }

            return _rp;
        }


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



        public SetPokerInsuranceTranRp SetPokerInsuranceTran(SetPokerInsuranceTranRt pRt) {
            SetPokerInsuranceTranRp _rp = new SetPokerInsuranceTranRp();
            int? _errCode = 0;
            string _msg = String.Empty;

            try {
                PokerInfo _info = new PokerInfo();
                _info.SetPokerInsuranceTran(pRt, ref _errCode, ref _msg);
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }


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









        public SetPokerInsuranceRatioRp SetPokerInsuranceRatio(SetPokerInsuranceRatioRt pRt) {
            SetPokerInsuranceRatioRp _rp = new SetPokerInsuranceRatioRp();
            int? _errCode = 0;
            string _msg = String.Empty;

            try {
                PokerInfo _info = new PokerInfo();
                _info.SetPokerInsuranceRatio(pRt, ref _errCode, ref _msg);
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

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

        public SetPokerInsuranceTranDtlRp SetPokerInsuranceTranDtl(SetPokerInsuranceTranDtlRt pRt) {
            SetPokerInsuranceTranDtlRp _rp = new SetPokerInsuranceTranDtlRp();
            int? _errCode = 0;
            string _msg = String.Empty;

            try {
                PokerInfo _info = new PokerInfo();
                _info.SetPokerInsuranceTranDtl(pRt, ref _errCode, ref _msg);
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }


    }
}
