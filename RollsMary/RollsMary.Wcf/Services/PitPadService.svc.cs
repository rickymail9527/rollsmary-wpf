using Newtonsoft.Json;
using RollsMary.Data;
using RollsMary.Data.DataContext.PitPadContext;
using RollsMary.Data.Infos.Place;
using RollsMary.Data.RequestModels.PitPad;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Wcf.Interfaces;
using RollsMary.Wcf.ResponseModels;
using RollsMary.Wcf.ResponseModels.PitPad;
using System;
using System.Collections.Generic;
using System.Data.Linq;
using System.Drawing;
using System.Linq;
using System.ServiceModel;

namespace RollsMary.Wcf.Services {
    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the class name "PitPadService" in code, svc and config file together.
    // NOTE: In order to launch WCF Test Client for testing this service, please select PitPadService.svc or PitPadService.svc.cs at the Solution Explorer and start debugging.
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public class PitPadService : IPitPadService {
        /// <summary>
        /// 版面:Ipad客人詳細
        /// Remark:20171010 客人詳細 新修改 增加wIpadWinLoss,wIpadStatus,wIpadEndTime ,wIpadRe mark 
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetFloorPlanRp GetFloorPlan(GetFloorPlanRt pRt) {
            GetFloorPlanRp _rp = new GetFloorPlanRp();
            string _msg = String.Empty;

            try {
                //1.增加wSetType (客人List果到, 新加黃色的定義, 如果果位客人的轉碼卡最後果次係加彩, 就全行show黃色); 增加wRollTranRID --20170622
                PitPadInfo _info = new PitPadInfo();
                _rp.wLst = _info.GetFloorPlan(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCheckActionAuthorityRp GetCheckActionAuthority(GetCheckActionAuthorityRt pRt) {
            GetCheckActionAuthorityRp _rp = new GetCheckActionAuthorityRp();
            string _msg = String.Empty;

            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wLst = _info.GetCheckActionAuthority(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetSysTableRp GetSysTable() {
            GetSysTableRp _rp = new GetSysTableRp();
            try {
                //Utils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);

                string _msg = String.Empty;
                PitPadInfo _info = new PitPadInfo();
                List<GetSysTableResult> _value = _info.GetSysTable(ref _msg);
                _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
                _rp.mSysTableLst = _value;
                if (!_msg.Equals(ResultMsg.OK.ToString())) {
                    _rp.mSysTableLst = null;
                }

                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (RequestException _re) {
                string _exParam = String.Empty;
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "CoreService_GetSysTable", _re, _exParam);
                _rp.msg = _re.Message;
                _rp.mSysTableLst = null;
            } catch (Exception _ex) {
                string _exParam = String.Empty;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "CoreService_GetSysTable", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
                _rp.mSysTableLst = null;
            }

            return _rp;
        }

        public GetLookUpRp GetLookUp() {
            GetLookUpRp _rp = new GetLookUpRp();
            try {
                //Utils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);

                string _msg = String.Empty;
                PitPadInfo _info = new PitPadInfo();
                List<GetLookUpResult> _value = _info.GetLookUp(ref _msg);
                _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
                _rp.mLst = _value;
                if (!_msg.Equals(ResultMsg.OK.ToString())) {
                    _rp.mLst = null;
                }

                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (RequestException _re) {
                string _exParam = String.Empty;
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "PitPadService_GetLookUp", _re, _exParam);
                _rp.msg = _re.Message;
                _rp.mLst = null;
            } catch (Exception _ex) {
                string _exParam = String.Empty;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "PitPadService_GetLookUp", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
                _rp.mLst = null;
            }

            return _rp;
        }

        public LoginRp UserLogin(UserLoginRt rt) {
            LoginRp _rp = new LoginRp();
            try {
                if (string.IsNullOrEmpty(rt.pUser) || (string.IsNullOrEmpty(rt.pPassword) && string.IsNullOrEmpty(rt.pDomain)))
                    throw new RequestException(ResultMsg.err_PARAMETER_ERROR.ToString());

                PitPadInfo _info = new PitPadInfo();
                string _msg = String.Empty;

                ProcessLogin_PitPadResult _r = _info.ProcessLogin(rt, ref _msg);
                _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
                if (_msg.Equals(ResultMsg.OK.ToString())) {
                    _rp.ProcessLogin = _r;
                    //_rp.bUsrId = _r.bUsrId;
                    //_rp.bCageCodeIn = _r.bCageCodeIn;
                    //_rp.wCompNo = _r.wCompNo;
                    //_rp.bToken = _r.bToken;
                    //_rp.wLineGrp = _r.wLineGrp;
                    //_rp.wRoleCd = _r.wRoleCd;
                    //_rp.RowID = _r.RowID;
                    //_rp.wSysLang = _r.wSysLang;
                    //_rp.RptUrlToken = true;
                    //_rp.WebHostAddr = Util.GetWebConfigValue("ReportWebHostAddress", "http://202.175.82.219:89/");
                }

                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                return _rp;
            } catch (RequestException _re) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_UserLogin", _re, _exParam);
                _rp.msg = _re.Message;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_UserLogin", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
            }

            return _rp;
        }

        public GetDocumentByCategoryTypeRp GetDocumentByCategoryType(GetDocumentByCategoryTypeRt pRt) {
            GetDocumentByCategoryTypeRp _rp = new GetDocumentByCategoryTypeRp();
            string _msg = String.Empty;

            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wLst = _info.GetDocumentByCategoryType(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wByteFileLst = new System.Collections.Generic.List<byte[]>();
                byte[] byteArray = null;
                if (_rp.wLst.Count > 0) {
                    Binary bin = _rp.wLst[0].wFileData;
                    _rp.wByteFileLst.Add(bin.ToArray());
                }
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        /// <summary>
        /// 版面:Ipad拖動客人入枱
        /// Remark:Task #38389 場面app修改ver3_修改sp(增加移到企位的功能)
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public SetFloorPlanSeatRp SetFloorPlanSeat(SetFloorPlanSeatRt pRt) {
            SetFloorPlanSeatRp _rp = new SetFloorPlanSeatRp();
            int? _errCode = 0;
            string _msg = String.Empty;

            try {
                PitPadInfo _info = new PitPadInfo();
                _info.SetFloorPlanSeat(pRt, ref _errCode, ref _msg);
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        /// <summary>
        /// 版面:ipad 客人詳細
        /// Remar:20171010 客人詳細 新修改,增加wIpadRemark, wIpadWinLoss, wIpadStatus, wIpadEndTime, wIpadCapitalRemark, wIpadLeaveRemark
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetCustWinLossRp GetCustWinLoss(GetCustWinLossRt pRt) {
            GetCustWinLossRp _rp = new GetCustWinLossRp();
            string _msg = String.Empty;

            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wLst = _info.GetCustWinLoss(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetLoginInfoRp GetLoginInfo(GetLoginInfoRt rt) {
            GetLoginInfoRp _rp = new GetLoginInfoRp();
            try {
                //AcsUtils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);

                string _msg = String.Empty;
                PitPadInfo _info = new PitPadInfo();
                //var compList = _info.GetCompany_UserControl(ref _msg);
                //rt.wCageCodeIn = compList.Where(x=>x.wCompNo == rt.wCompNo).Select(x=>x.wCageCodeIn).FirstOrDefault();
                GetLoginInfoResult _value = _info.GetLoginInfo(rt, ref _msg);
                _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
                _rp.mLoginInfo = _value;
                if (!_msg.Equals(ResultMsg.OK.ToString())) {
                    _rp.mLoginInfo = null;
                }

                _rp.msg = _msg;
            } catch (RequestException _re) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetLoginInfo", _re, _exParam);
                _rp.msg = _re.Message;
                _rp.mLoginInfo = null;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetLoginInfo", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
                _rp.mLoginInfo = null;
            }

            return _rp;
        }

        public GetCompTableRp GetCompTable(GetCompTableRt pRt) {
            GetCompTableRp _rp = new GetCompTableRp();
            string _msg = String.Empty;

            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wLst = _info.GetCompTable(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCurrListRp GetCurrList(GetCurrListRt pRt) {
            GetCurrListRp _rp = new GetCurrListRp();
            string _msg = String.Empty;

            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wLst = _info.GetCurrList(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetChipListRp GetChipList(GetChipListRt pRt) {
            GetChipListRp _rp = new GetChipListRp();
            string _msg = String.Empty;

            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wLst = _info.GetChip(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetIOUByRollTranNo_PLACERp GetIOUByRollTranNo_PLACE(GetIOUByRollTranNo_PLACERt pRt) {
            GetIOUByRollTranNo_PLACERp _rp = new GetIOUByRollTranNo_PLACERp();
            string _msg = String.Empty;

            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wLst = _info.GetIOUByRollTranNo_PLACE(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetBPlayTranDtlRp GetBPlayTranDtl(GetBPlayTranDtlRt pRt) {
            GetBPlayTranDtlRp _rp = new GetBPlayTranDtlRp();
            string _msg = String.Empty;

            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wLst = _info.GetBPlayTranDtl(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetBPlayTranAgentRp GetBPlayTranAgent(GetBPlayTranAgentRt pRt) {
            GetBPlayTranAgentRp _rp = new GetBPlayTranAgentRp();
            string _msg = String.Empty;

            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wLst = _info.GetBPlayTranAgent(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCustomerUCRp GetCustomerUC(GetCustomerUCRt pRt) {
            GetCustomerUCRp _rp = new GetCustomerUCRp();
            string _msg = String.Empty;

            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wCustomerLst = _info.GetCustomer_UserControl(pRt, ref _msg);
                _rp.wRecordCount = _rp.wCustomerLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wCustomerLst = null;
            }

            return _rp;
        }

        /// <summary>
        /// 版面:ipad 客人詳細
        /// Remar:20171010 客人詳細 新修改,增加wInputType
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetCustWinLossRemarkRp GetCustWinLossRemark(GetCustWinLossRemarkRt pRt) {
            GetCustWinLossRemarkRp _rp = new GetCustWinLossRemarkRp();
            string _msg = String.Empty;

            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wLst = _info.GetCustWinLossRemark(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCustomerRp GetCustomer(GetCustomerRt pRt) {
            GetCustomerRp _rp = new GetCustomerRp();
            string _msg = String.Empty;

            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wLst = _info.GetCustomer(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        /// <summary>
        /// 版面:Ipad客人詳細
        /// Remark:20171010 客人詳細 新修改 增加wIpadWinLoss,wIpadStatus,wIpadEndTime ,wIpadRemark,wIpadCapitalRemark,wIpadLeaveRemark
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public SetCustWinLossRp SetCustWinLoss(SetCustWinLossRt pRt) {
            SetCustWinLossRp _rp = new SetCustWinLossRp();
            string _msg = String.Empty;
            int? _errCode = 0;

            try {
                PitPadInfo _info = new PitPadInfo();
                //SMSInfo _smsInfo = new SMSInfo();
                _rp.wCustWinLossRowID = _info.SetCustWinLoss(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

                //if (string.IsNullOrEmpty(_msg)) {
                /*
                SetTransferSMSRt smsRt = new SetTransferSMSRt();
                smsRt.pRowID = _rp.wCustWinLossRowID;
                smsRt.pAgentCodeIn = pRt.pData.wAgentCodeIn;
                smsRt.pSMSType = SMSTemplateType.SMS_CUSTWINLOSS_OPEN;
                smsRt.pPrevStatus = 'O';
                smsRt.pIsAddCapital = false;
                smsRt.pIsPreStatusAddCap = false;
                smsRt.pCompNo = pRt.pData.wCompNo;
                smsRt.pCurrCode = pRt.pData.wCurrCode;
                smsRt.pCageCodeIn = pRt.pData.wCageCodeIn;
                smsRt.wActionType = 'I';
                _smsInfo.SetTransferSMS(smsRt, ref _msg);
                */
                //}

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public GetCustWinLossStaffRp GetCustWinLossStaff(GetCustWinLossStaffRt pRt) {
            GetCustWinLossStaffRp _rp = new GetCustWinLossStaffRp();
            string _msg = String.Empty;

            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wLst = _info.GetCustWinLossStaff(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetCustWinLossStaffRp SetCustWinLossStaff(SetCustWinLossStaffRt pRt) {
            SetCustWinLossStaffRp _rp = new SetCustWinLossStaffRp();
            int? _errCode = 0;
            string _msg = String.Empty;
            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wLst = _info.SetCustWinLossStaff(pRt, ref _errCode, ref _msg);

                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetRollTranInForPlaceByCageRp GetRollTranInForPlaceByCage(GetRollTranInForPlaceByCageRt pRt) {
            GetRollTranInForPlaceByCageRp _rp = new GetRollTranInForPlaceByCageRp();
            string _msg = String.Empty;

            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wLst = _info.GetRollTranInForPlaceByCage(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        //public GetRollTranDtlByTranRp GetRollTranDtlByTran(GetRollTranDtlByTranRt pRt) {
        //    GetRollTranDtlByTranRp _rp = new GetRollTranDtlByTranRp();
        //    string _msg = String.Empty;

        //    try {
        //        PitPadInfo _info = new PitPadInfo();
        //        _rp.wLst = _info.GetRollTranDtlByTran(pRt, ref _msg);
        //        _rp.wRecordCount = _rp.wLst.Count;
        //        _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
        //    } catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //        _rp.wLst = null;
        //    }

        //    return _rp;
        //}

        public GetCompany_UserControlRp GetCompany_UserControl() {
            GetCompany_UserControlRp _rp = new GetCompany_UserControlRp();
            string _msg = String.Empty;

            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wLst = _info.GetCompany_UserControl(ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCustInfo_PlaceRp GetCustInfo_Place(GetCustInfo_PlaceRt pRt) {
            GetCustInfo_PlaceRp _rp = new GetCustInfo_PlaceRp();
            string _msg = String.Empty;

            try {
                PitPadInfo _info = new PitPadInfo();
                //marco: 正常要跟系統, 場面現在的截便時間
                var shift = _info.GetPlaceShift(new GetPlaceShiftRt() { pCompNo = pRt.pCompNo, pCageCodeIn = pRt.pCageCodeIn, bCageCodeIn = pRt.bCageCodeIn, bPageSize = 99999, bPageNum = 1 }, ref _msg).Where(x => x.wComplete == 0).FirstOrDefault();
                if (shift == null) {
                    throw new Exception("Can't find the current shift");
                }

                pRt.pDate = shift.wDate; //= new DateTime(2016, 3, 3)
                _rp.wLst = _info.SC_GETCustInfo(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        /// <summary>
        /// 版面:ipad 客人詳細
        /// Remar:20171010 客人詳細 新修改,增加wInputType的參數
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetRemarkRp GetRemark(GetRemarkRt pRt) {
            GetRemarkRp _rp = new GetRemarkRp();
            string _msg = String.Empty;

            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wLst = _info.GetRemark(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        /// <summary>
        /// 版面:ipad 客人詳細
        /// Remar:20171010 客人詳細 新修改,增加wInputType
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public SetRemarkRp SetRemark(SetRemarkRt pRt) {
            SetRemarkRp _rp = new SetRemarkRp();
            int? _errCode = 0;
            string _msg = String.Empty;

            try {
                PitPadInfo _info = new PitPadInfo();
                _info.SetRemark(pRt, ref _errCode, ref _msg);
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public GetCustWinLossTranByCustomerRp GetCustWinLossTranByCustomer(GetCustWinLossTranByCustomerRt pRt) {
            GetCustWinLossTranByCustomerRp _rp = new GetCustWinLossTranByCustomerRp();
            string _msg = String.Empty;

            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wLst = _info.GetCustWinLossTranByCustomer(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        //public GetPlaceShiftRp GetPlaceCurrentShift(GetPlaceShiftRt pRt) {
        //    GetPlaceShiftRp _rp = new GetPlaceShiftRp();
        //    string _msg = String.Empty;

        //    try {
        //        PitPadInfo _info = new PitPadInfo();
        //        _rp.wLst = _info.GetPlaceShift(pRt, ref _msg).Where(x=>x.wComplete == 0).ToList();
        //        _rp.wRecordCount = _rp.wLst.Count;
        //        _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
        //    } catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //        _rp.wLst = null;
        //    }

        //    return _rp;
        //}

        //The semantic of the "ref" keyboard only makes sense for passing parameters within the same app domain. 
        //A WCF service is a completely different story, in a service call, the parameter is spanning across processes or even different machines.
        public GetCapitalLeaveAmtRp GetCapitalLeaveAmt(long pCustWinLossRID, List<GetRemark_PLACEResult> pCapitalRemarkChangeList, List<GetRemark_PLACEResult> pLeaveRemarkChangeList, decimal pCapitalRemarkAmt, decimal pLeaveRemarkAmt) {
            CalWinLoss_PitPad _calWinLoss = new CalWinLoss_PitPad();
            GetCapitalLeaveAmtRp rp = new GetCapitalLeaveAmtRp();
            decimal pCapitalCashAmt = decimal.Zero;
            rp.wCapitalLeaveAmtStr = _calWinLoss.GetCapitalLeaveAmt(pCustWinLossRID, pCapitalRemarkChangeList, pLeaveRemarkChangeList, ref pCapitalRemarkAmt, ref pLeaveRemarkAmt, ref pCapitalCashAmt);
            rp.wCapitalRemarkAmt = pCapitalRemarkAmt;
            rp.wLeaveRemarkAmt = pLeaveRemarkAmt;
            rp.msg = "OK";

            return rp;
        }

        public decimal CalWinLossAmt(long pRelateCustWLTranRID, long pCustWinLossRID, string pRollTranNo, GetRemarkRp pCapitalRemarkChangeList, GetRemarkRp pLeaveRemarkChangeList) {
            decimal winLossAmt = decimal.Zero;

            try {
                CalWinLoss_PitPad _calWinLoss = new CalWinLoss_PitPad();
                winLossAmt = _calWinLoss.CalWinLossAmt(pRelateCustWLTranRID, pCustWinLossRID, pRollTranNo, pCapitalRemarkChangeList.wLst, pLeaveRemarkChangeList.wLst);
                return winLossAmt;
            } catch (Exception _ex) {
                winLossAmt = 0;
            }

            return winLossAmt;
        }

        public GetTable_MaroonRp GetTable_Maroon(GetTable_MaroonRt pRt) {
            GetTable_MaroonRp _rp = new GetTable_MaroonRp();
            string _msg = String.Empty;

            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wLst = _info.GetTable_Maroon(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public CheckCustWinLossSeatRp CheckCustWinLossSeat(CheckCustWinLossSeatRt pRt) {
            CheckCustWinLossSeatRp _rp = new CheckCustWinLossSeatRp();
            string _msg = String.Empty;

            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wIsCheck = _info.CheckCustWinLossSeat(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wIsCheck = false;
            }

            return _rp;
        }

        /// <summary>
        ///版面:IPad抄錶
        ///Remark: 抄錶上面的戶口,佔成,本金等信息
        /// </summary>

        public GetCustWinLossReadingInfoRp GetCustWinLossReadingInfo(GetCustWinLossReadingInfoRt pRt) {
            GetCustWinLossReadingInfoRp _rp = new GetCustWinLossReadingInfoRp();
            string _msg = string.Empty;
            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wLst = _info.GetCustWinLossReadingInfo(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        /// <summary>
        ///版面：IPAD抄錶
        ///Remark: 抄錶下面的庄、閒等List
        /// </summary>
        public GetCustWinLossReadingRp GetCustWinLossReading(GetCustWinLossReadingRt pRt) {
            GetCustWinLossReadingRp _rp = new GetCustWinLossReadingRp();
            string _msg = string.Empty;
            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wLst = _info.GetCustWinLossReading(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        /// <summary>
        /// 抄錶Set
        /// </summary>
        public SetCustWinLossReadingRp SetCustWinLossReading(SetCustWinLossReadingRt pRt) {
            SetCustWinLossReadingRp _rp = new SetCustWinLossReadingRp();
            string _msg = string.Empty;
            int? _errCode = null;
            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.ReturnRowID = _info.SetCustWinLossReading(pRt, ref _errCode, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.ReturnRowID = -1;
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        /// <summary>
        /// 版面: Ipad 拖動客人入枱
        /// Remark:Task #38389 場面app修改ver3_修改sp(增加移到企位的功能)
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public SetCustWinLossTranForTableRp SetCustWinLossTranForTable(SetCustWinLossTranForTableRt pRt) {
            SetCustWinLossTranForTableRp _rp = new SetCustWinLossTranForTableRp();
            string _msg = string.Empty;
            int? _errCode = null;
            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.ReturnRowID = _info.SetCustWinLossTranForTable(pRt, ref _errCode, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.ReturnRowID = -1;
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public SetCustWinLossTableStaffRp SetCustWinLossTableStaff(SetCustWinLossTableStaffRt pRt) {
            SetCustWinLossTableStaffRp _rp = new SetCustWinLossTableStaffRp();
            string _msg = string.Empty;
            int? _errCode = null;
            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.ReturnRowID = _info.SetCustWinLossTableStaff(pRt, ref _errCode, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.ReturnRowID = -1;
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public SetCustWinLossTableStaff_ShifCutRp SetCustWinLossTableStaff_ShifCut(SetCustWinLossTableStaff_ShifCutRt pRt) {
            SetCustWinLossTableStaff_ShifCutRp _rp = new SetCustWinLossTableStaff_ShifCutRp();
            string _msg = string.Empty;
            int? _errCode = null;
            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.ReturnRowID = _info.SetCustWinLossTableStaff_ShifCut(pRt, ref _errCode, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.ReturnRowID = -1;
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        /// <summary>
        /// ipad圍數
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetCustWinLossIPadTableAmtRp GetCustWinLossIPadTableAmt(GetCustWinLossIPadTableAmtRt pRt) {
            GetCustWinLossIPadTableAmtRp _rp = new GetCustWinLossIPadTableAmtRp();
            string _msg = string.Empty;
            int? _errCode = null;
            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wLst = _info.GetCustWinLossIPadTableAmt(pRt, ref _errCode, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.ReturnRowID = -1;
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        /// <summary>
        /// 版面: ipad場面平面圖->交接
        /// Remark:增加檯面數 wTableAmt_IPad 20171117
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetCustWinLossTableStaff_ShifCutRp GetCustWinLossTableStaff_ShifCut(GetCustWinLossTableStaff_ShifCutRt pRt) {
            GetCustWinLossTableStaff_ShifCutRp _rp = new GetCustWinLossTableStaff_ShifCutRp();
            string _msg = string.Empty;
            int? _errCode = null;
            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wLst = _info.GetCustWinLossTableStaff_ShifCut(pRt, ref _errCode, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.ReturnRowID = -1;
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public GetRemark_InReading_PLACERp GetRemark_InReading_PLACE(GetRemark_InReading_PLACERt pRt) {
            GetRemark_InReading_PLACERp _rp = new GetRemark_InReading_PLACERp();
            string _msg = string.Empty;
            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wLst = _info.GetRemark_InReading_PLACE(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentByAgentCodeUCRp GetAgentByAgentCodeUC(GetAgentByAgentCodeUCRt pRt) {
            GetAgentByAgentCodeUCRp _rp = new GetAgentByAgentCodeUCRp();

            string _msg = String.Empty;

            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.mAgentData = _info.GetAgentByAgentCodeUC(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.mAgentData = null;
            }

            return _rp;
        }

        public GetQuickTranRequestByRowIDRp GetQuickTranRequestByRowID(GetByRowIdRt pRt) {
            GetQuickTranRequestByRowIDRp _rp = new GetQuickTranRequestByRowIDRp();
            string _msg = string.Empty;
            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wLst = _info.GetQuickTranRequestByRowID(pRt.RowID, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetQuickTranRequestByStaffRp GetQuickTranRequestByStaff(GetQuickTranRequestByStaffRt pRt) {
            GetQuickTranRequestByStaffRp _rp = new GetQuickTranRequestByStaffRp();
            string _msg = string.Empty;
            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wLst = _info.GetQuickTranRequestByStaff(pRt.pFollowBy, pRt.pCompNo, pRt.pDeviceUID, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetUserEnquiryLogRp SetUserEnquiryLog(SetUserEnquiryLogRt pRt) {
            SetUserEnquiryLogRp _rp = new SetUserEnquiryLogRp();
            string pMsg = string.Empty;
            int? pErrCode = 0;
            try {
                PitPadInfo _info = new PitPadInfo();
                _info.SetUserEnquiryLog(pRt, ref pErrCode, ref pMsg);
                _rp.msg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                _rp.ErrCode = pErrCode;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (pMsg ?? "");
            }

            return _rp;
        }

        public SetQuickTranRequestRp SetQuickTranRequest(SetQuickTranRequestRt pRt) {
            SetQuickTranRequestRp _rp = new SetQuickTranRequestRp();
            string _msg = string.Empty;
            int? _errCode = null;
            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.ReturnRowID = _info.SetQuickTranRequest(pRt, ref _errCode, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.ReturnRowID = -1;
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public SUNCRM_GetAgentRp GetAgentBySPNameAndParam(string spName, string[] param) {
            SUNCRM_GetAgentRp _rp = new SUNCRM_GetAgentRp();
            string _msg = string.Empty;
            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.agent = _info.GetAgentBySPNameAndParam(spName, param, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public SetQuickTranRequestWithLoginUsrRp SetQuickTranRequestWithLoginUsr(SetQuickTranRequestWithLoginUsrRt pRt) {
            SetQuickTranRequestWithLoginUsrRp _rp = new SetQuickTranRequestWithLoginUsrRp();
            string _msg = string.Empty;
            int? _errCode = null;
            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.ReturnRowID = _info.SetQuickTranRequestWithLoginUsr(pRt, ref _errCode, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.ReturnRowID = -1;
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        /// <summary>
        /// 版面:Ipad平面圖-> 圍數
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetCustWinLossDtl_DraftRp GetCustWinLossDtl_Draft(GetCustWinLossDtl_DraftRt pRt) {
            GetCustWinLossDtl_DraftRp _rp = new GetCustWinLossDtl_DraftRp();
            string _msg = string.Empty;
            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wLst = _info.GetCustWinLossDtl_Draft(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        /// <summary>
        /// 版面:Ipad平面圖-> 圍數
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public SetCustWinLossDtl_DraftRp SetCustWinLossDtl_Draft(SetCustWinLossDtl_DraftRt pRt) {
            SetCustWinLossDtl_DraftRp _rp = new SetCustWinLossDtl_DraftRp();
            string _msg = string.Empty;
            int? _errCode = null;
            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.ReturnRowID = _info.SetCustWinLossDtl_Draft(pRt, ref _errCode, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.ReturnRowID = -1;
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public void SetIpadCrashLog(SetIpadCrashLogRt pRt) {
            try {
                PitPadInfo _info = new PitPadInfo();
                _info.SetIpadCrashLog(pRt);
            } catch (Exception _ex) {
            }
        }

        /// <summary>
        /// ipad check network
        /// </summary>
        /// <returns></returns>
        public string CheckNetwork() {
            return "OK";
        }

        public GetVersionRp GetVersion(GetVersionRt pRt) {
            GetVersionRp _rp = new GetVersionRp();
            string _msg = string.Empty;
            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wLst = _info.GetVersion(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentQRCodeRp GetAgentQRCode(string wAgentCode, string wCName, string wMemberCardNo) {
            GetAgentQRCodeRp _rtn = new GetAgentQRCodeRp();
            string msg = string.Empty;
            try {
                if (wAgentCode == null) {
                    wAgentCode = "";
                }
                if (wCName == null) {
                    wCName = "";
                }
                if (wMemberCardNo == null) {
                    wMemberCardNo = "";
                }
                var _str = wAgentCode + "|" + string.Empty + "|" + wCName + "|" + string.Empty + "|" + wMemberCardNo;
                SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                _symCrpt.Salt = Share.Resources.DbLang.wSalt2;
                string _encryptedStr = _symCrpt.Encrypt(_str).Replace('=', ';');
                var _qrCode = Utils.StringToQRCode("``a" + Func.StringToNonCaseSensitive(_encryptedStr, false, '-') + "``z");
                ImageConverter converter = new ImageConverter();
                byte[] bytes = (byte[])converter.ConvertTo(_qrCode.GetGraphic(4), typeof(byte[]));
                if (bytes != null && bytes.Length > 0) {
                    _rtn.msg = "OK";
                    _rtn.QRCode = bytes;
                } else {
                    _rtn.msg = "ERROR";
                }
            } catch (Exception) {
                _rtn.msg = "ERROR";
            }

            return _rtn;
        }

        public GetRoleFunctionList_ByTypeRp GetRoleFunctionList(GetRoleFunctionList_ByTypeRt pRt) {
            GetRoleFunctionList_ByTypeRp _rp = new GetRoleFunctionList_ByTypeRp();
            string _msg = String.Empty;

            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wLst = _info.GetRoleFunctionList(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        #region MD接觸
        public ResponseModels.SetBaseRp SetProcessMDContactNotes(SetProcessMDContactNotesRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            ResponseModels.SetBaseRp _rtn = new ResponseModels.SetBaseRp();

            try {
                PitPadInfo _info = new PitPadInfo();
                _rtn.ReturnRowID = _info.SetProcessMDContactNotes(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.ReturnRowID = -1;
            }

            return _rtn;
        }

        public GetRollTranInForPlaceByCageV2Rp GetRollTranInForPlaceByCageV2(GetRollTranInForPlaceByCageV2Rt pRt) {
            GetRollTranInForPlaceByCageV2Rp _rp = new GetRollTranInForPlaceByCageV2Rp();
            string _msg = String.Empty;

            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wLst = _info.GetRollTranInForPlaceByCageV2(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentTypeRatioRp GetAgentTypeRatio(GetAgentTypeRatioRt pRt) {
            GetAgentTypeRatioRp _rp = new GetAgentTypeRatioRp();
            string _msg = string.Empty;
            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wLst = _info.GetAgentTypeRatio(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.wLst = null;
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetMDContactNotesByRollTranNoRp GetMDContactNotesByRollTranNo(GetMDContactNotesByRollTranNoRt pRt) {
            GetMDContactNotesByRollTranNoRp _rp = new GetMDContactNotesByRollTranNoRp();
            string _msg = string.Empty;
            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wLst = _info.GetMDContactNotesByRollTranNo(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.wLst = null;
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetAgent_ByKeyRp GetAgent_ByKey(GetAgentByKeyRt pRt) {
            GetAgent_ByKeyRp _rp = new GetAgent_ByKeyRp();
            string _msg = string.Empty;
            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wResult = _info.GetAgent_ByKey(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
            }
            return _rp;
        }

        public GetMDContactNotesDtlLstRp GetMDContactNotesDtlLst(GetMDContactNotesDtlLstRt pRt) {
            GetMDContactNotesDtlLstRp _rp = new GetMDContactNotesDtlLstRp();
            string _msg = String.Empty;

            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wLst = _info.GetMDContactNotesDtlLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        #endregion

        public GetAgentSummary_PitPadRp GetAgentSummary_PitPad(GetAgentSummary_PitPadRt pRt) {
            GetAgentSummary_PitPadRp _rp = new GetAgentSummary_PitPadRp();

            string _msg = String.Empty;

            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wData = _info.GetAgentSummary_PitPad(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public GetAgentSummary_AgentAuth_PitPadRp GetAgentSummary_AgentAuth_PitPad(GetAgentSummary_AgentAuth_PitPadRt pRt) {
            GetAgentSummary_AgentAuth_PitPadRp _rp = new GetAgentSummary_AgentAuth_PitPadRp();

            string _msg = String.Empty;

            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wLst = _info.GetAgentSummary_AgentAuth_PitPad(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentIdentityLstRp GetAgentIdentityLst(GetAgentIdentityLstRt pRt) {
            GetAgentIdentityLstRp _rp = new GetAgentIdentityLstRp();

            string _msg = String.Empty;

            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wLst = _info.GetAgentIdentityLst(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetAgentFollowRp GetAgentFollow(GetAgentFollowRt pRt) {
            GetAgentFollowRp _rp = new GetAgentFollowRp();

            string _msg = String.Empty;

            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wLst = _info.GetAgentFollow(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetAgentFollowDtl_ByAgentCodeInRp GetAgentFollowDtl_ByAgentCodeIn(GetAgentFollowDtl_ByAgentCodeInRt pRt) {
            GetAgentFollowDtl_ByAgentCodeInRp _rp = new GetAgentFollowDtl_ByAgentCodeInRp();

            string _msg = String.Empty;

            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wLst = _info.GetAgentFollowDtl_ByAgentCodeIn(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetAgentRelation_DisplayRp GetAgentRelation_Display(GetAgentRelation_DisplayRt pRt) {
            GetAgentRelation_DisplayRp _rp = new GetAgentRelation_DisplayRp();

            string _msg = String.Empty;

            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wLst = _info.GetAgentRelation_Display(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        /// <summary>
        /// 開場完場 查詢Agent Level Bar
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentLevel_PitPadRp GetAgentLevel_PitPad(GetAgentLevel_PitPadRt pRt) {
            GetAgentLevel_PitPadRp _rp = new GetAgentLevel_PitPadRp();

            string _msg = String.Empty;

            try {
                PitPadInfo _info = new PitPadInfo();
                _rp.wLst = _info.GetAgentLevel_PitPad(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetBaseRp SetOpenTranRequest(SetOpenTranRequestRt pRt) {
            SetBaseRp _rp = new SetBaseRp();
            int? _errCode = 0;
            string _msg = String.Empty;

            try {
                PitPadInfo _info = new PitPadInfo();
                _info.SetOpenTranRequest_PitPad(pRt, ref _errCode, ref _msg);
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }
    }
}
