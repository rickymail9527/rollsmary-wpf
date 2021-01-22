using AcsFabric.Data.Helper;
using Newtonsoft.Json;
using RollsMary.Data.Infos.SMS;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst.Poker;
using RollsMary.Share.Helper;
using RollsMary.Share.Resources;
using RollsMary.WebAPI.POKER.DataContext;
using RollsMary.WebAPI.POKER.Models;
using RollsMary.WebAPI.POKER.Models.RequestModels;
using RollsMary.WebAPI.POKER.Models.ResponseModels;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Drawing;
using System.Drawing.Text;
using System.IO;
using System.Linq;
using System.Net.Http;
using System.Security.Cryptography;
using System.Text;
using System.Web;
using System.Xml.Linq;
using static RollsMary.WebAPI.POKER.Models.RequestModels.GetPokerReserveLstRp;

namespace RollsMary.WebAPI.POKER.Info {
    public class DataAccessObject {
        public string __cs = ConfigurationManager.ConnectionStrings["SUNERPConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["SUNERPConnectionString"].ConnectionString;
        public string __csMary = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;
        public ApiPokerMapping __mapping = new ApiPokerMapping();
        public PokerErrorOptLst __errorLst = new PokerErrorOptLst();
        private const string __publickey = "MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQCJO4Odze/jJZjjSS1nuyVVaVmN"
                                        + "PyvgzRybqmWJIKLBvne3aPqA4cueqQJGW2+xURK7IWK7ki8qXV5+VuT2i0GJGUmF"
                                        + "ekJoTkiEsFbi5CH2eLSzP5XgC3wnh7QFbR+J6w5wLf/2iqv9LgR6aGbd105M4jUD"
                                        + "/istN+UaaS0xd5YEIQIDAQAB";
        private const string __publickeyXML = "<RSAKeyValue><Modulus>zS4K2znCUwKSgckZQMoKh9bXOPYKelbU6Q4AxhDPWaZaSh9qY/RJ/7fBaUmSAhLMqjlDiBrtQd81DjhJ5bIypnSYGNA+i11LHDUGhCvVR5fM9gLkmsGMy/3McIicM+Jv5nzaYAb+zWX26hy2o7j0+al6/IPwyBGGTIU3dkNwUmU=</Modulus><Exponent>AQAB</Exponent></RSAKeyValue>";

        private const string __privatekey = "-----BEGIN RSA PRIVATE KEY-----"
                                          + "MIICWwIBAAKBgFogNqhfnnZuVIZEbQCanLlFprWjg+H/O++VVvyyVy9uH+wkMP5P"
                                          + "EOtlVmVoiNjAyRWBpVt2aedfMFn6Tk+MbhmTQ/RnNcjx1LEdSF9Zk9LbWEDmrlgq"
                                          + "G1Ze8OzsSdRf8B7VZLBs6s7PAztu0WJnwfGS1N9uuWmkRAvjtvOX0/S3AgMBAAEC"
                                          + "gYAg37kwJ1ikuE/KffEIlFzwU5CglplHeRMCrAWDvQWCPngUaYsZZ/uy8U7XRI8O"
                                          + "CRwP5S9Msl+kzprTZzLjX0TVTg8T4Mnn6U38q0OLEaM5IRMmD+Wynv9oYtz7pLMq"
                                          + "NAwekxbT6asuewyqQh4ifIDxaoiIxAmsb2DlQMfOIbxi2QJBAKbOMsmFgSFkrorB"
                                          + "V3tVIZwwcoLqyhWv7UrhXNgsc4pufSgS5/IXJmzzzK321vkW3NMOXLOevOI9ehJv"
                                          + "qFEkFA0CQQCKUW6O1mL1nBl58qn1X5JZDscV7B2H5SAgGAR9Slt6KlXay+jAZwt+"
                                          + "LkK9zuBDOk4Jl+8L/ua0PVQ2NfJBs6bTAkBgGNLxflRSZKqZjaFUkEr4rICMI6+g"
                                          + "puXSCdtvPsyhp926xImT0vp0MlBsuJRIlH9LqC6H3J98x2YYUPNrK5nRAkBMq+cE"
                                          + "9oHUc7sLhiAADAIrq61f0YptEe1E3QtgCB+9EEqXBgD25ifQwgPtAwf9PAyV9Mpl"
                                          + "c96eeoB7rFulX9hRAkEAjdqxIU+YTL41vrEZ2pCn3nWkf/9VRRZZejA3LFyUempA"
                                          + "Aq6Hgnt7fkJZO1G4tA5T19XNzHjI3kaEq7YB+jo9Pg=="
                                          + "-----END RSA PRIVATE KEY-----";

        private const string __privateKeyXML = "<RSAKeyValue><Modulus>zS4K2znCUwKSgckZQMoKh9bXOPYKelbU6Q4AxhDPWaZaSh9qY/RJ/7fBaUmSAhLMqjlDiBrtQd81DjhJ5bIypnSYGNA+i11LHDUGhCvVR5fM9gLkmsGMy/3McIicM+Jv5nzaYAb+zWX26hy2o7j0+al6/IPwyBGGTIU3dkNwUmU=</Modulus><Exponent>AQAB</Exponent><P>93qSZ9gp38sNdxBUgXGiZhEDk4GyTtt7yVOPeI7ro+g1U0KHtbTggJYwNgy9/sYjYvhGWBQPVVcYsi+A5jJQMQ==</P><Q>1D6fOpf0d40qDMix/GHv1ezsvTnhdZroqPGXAGXL8032Pwzm1IV3soN3K9Zbi+5UKriG1fE6uk66VQbAfC1sdQ==</Q><DP>GzEznwdoanekLh30OxjiUDa0XuPUVMfXDSMKU6PYjnT4TwKzaKrMNDTMbVPvGGxq/PfsusbRfH4Kb6G6lxCWMQ==</DP><DQ>tQMXX6x69X7yLub3TQzls+gVW6jCjT9pT7SDGPa4gy+pZMqHDxcpJ5kRiNSPTP8czzaC4HGUqZI9Pgi9HurKhQ==</DQ><InverseQ>Xhr6yWWxdoKh/+Jib7KTjrWZ+QfXOTtCsP3niMW6i00dzS7IMqow992C//ZIT1wf/HxGWr2FSVyyrKY8Yn3fYg==</InverseQ><D>hd+506qPIWx3PVmCMaTiVBmY2iCnW4WWa+3oEVPchukk1mJDH67ALaqu9sy7CMFNau/sIT04exdxXbLafJXVt1w7/GkF3FraTd9RCETl9nhNzrCdVmMCIFOI1Yj7Rf0rUMtCFyjKYpHqjmSqK+nby0jolhQgkFoXJg5SKTeEg8E=</D></RSAKeyValue>";


        //0.1 user_login
        public CageLoginRp CageLogin(CageLoginRt pRt) {
            CageLoginRp _rp = new CageLoginRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            _rp.code = "0";
            _rp.msg = string.Empty;

            if (string.IsNullOrEmpty(pRt.LoginID) || string.IsNullOrEmpty(pRt.LoginPW)) {
                _rp.code = "990";//(int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _rp.msg = __errorLst.GetErrorMsgByCode(_rp.code);//SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (POKERDataContext _dc = new POKERDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        List<POKER_ActionCageLoginResult> _lst = new List<POKER_ActionCageLoginResult>();
                        POKER_ActionCageLoginResult _data = new POKER_ActionCageLoginResult();
                        Hash _hash = new Hash(Hash.ServiceProviderEnum.SHA1);
                        _hash.Salt = Lang.wSalt;
                        _lst = _dc.POKER_ActionCageLogin(pRt.LoginID, _hash.Encrypt(pRt.LoginPW), ref _errCode, ref _errMsg).ToList();

                        _rp.code = _errCode.ToString();
                        _rp.msg = _errMsg;

                        if (_lst.Any() && _errCode == 0) {
                            _rp = _lst.FirstOrDefault().CastWithPropertyNames<CageLoginRp>();
                        }
                    }
                } catch (Exception _ex) {
                    _rp.code = "999";
                    _rp.msg = _ex.Message;
                }
            }

            Logging("user_login", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0);
            //InspectError(_errCode, _errMsg);
            return _rp;
        }

        //0.2 player_login
        public List<AgentLoginRp> AgentLogin(AgentLoginRt pRt) {
            List<AgentLoginRp> _rp = new List<AgentLoginRp>();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (POKERDataContext _dc = new POKERDataContext(__cs)) {
                    _dc.CommandTimeout = 45;

                    List<POKER_AgentLoginResult> _lst = new List<POKER_AgentLoginResult>();
                    POKER_AgentLoginResult _data = new POKER_AgentLoginResult();
                    Hash _hash = new Hash(Hash.ServiceProviderEnum.SHA1);
                    _hash.Salt = Lang.wSalt;
                    _lst = _dc.POKER_AgentLogin(pRt.AreaCode, pRt.PhoneNo, pRt.Password, ref _errCode, ref _errMsg).ToList();

                    if (_lst.Any() && _errCode == 0) {
                        //_rp = _lst.CastWithPropertyNames<List<AgentLoginRp>>();
                        _rp = _lst.Select(s => s.CastWithPropertyNames<AgentLoginRp>()).ToList();
                    }
                    foreach (AgentLoginRp al in _rp) {
                        al.MobileId = 10101;
                        al.AgentId = 3117;
                        al.AgentCodeIn2 = al.AgentCodeIn;

                    }
                }
            } catch (Exception _ex) {

            }

            Logging("player_login", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0);
            //InspectError(_errCode, _errMsg);
            return _rp;
        }

        //0.3 test_encrypt
        public EncryptRp TestEncrypt(EncryptRt pt) {
            EncryptRp _rtn = new EncryptRp();
            //Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
            //_rtn.Dencrypt = Share.Helper.API_Cryptography.Decrypt(__privatekey, pt.EncryptIVR);

            RSACryptoServiceProvider _rsa = new RSACryptoServiceProvider();
            //_rsa.FromXmlString(__publickeyXML);
            //string pCypher = Convert.ToBase64String(_rsa.Encrypt(Encoding.UTF8.GetBytes(pt.EncryptIVR), true));


            _rsa.FromXmlString(__privateKeyXML);
            _rtn.Dencrypt = Encoding.UTF8.GetString(_rsa.Decrypt(Convert.FromBase64String(pt.EncryptIVR), false));

            return _rtn;
        }

        //1.1 get_agent_profile
        public GetAgentProfileRp GetAgentProfile(GetAgentProfileRt pRt) {
            string _msg = "";
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;

            GetAgentProfileRp _rtn = new GetAgentProfileRp();
            _rtn.wDatetime = DateTime.UtcNow;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn)) {
                _rtn.wCode = 991;
                _rtn.wSuccess = false;
                _rtn.wMessage = __errorLst.GetErrorMsgByCode(_rtn.wCode.ToString());
            } else {
                try {
                    using (POKERDataContext _dc = new POKERDataContext(__csMary)) {
                        POKER_GetAgentProfileResult _result = new POKER_GetAgentProfileResult();
                        List<POKER_GetAgentProfileResult> _resultList = _dc.POKER_GetAgentProfile(pRt.pAgentCodeIn).ToList();
                        List<TelItem> _telList = new List<TelItem>();
                        if (_resultList.Count() > 0) {
                            foreach (POKER_GetAgentProfileResult item in _resultList) {
                                if ((!String.IsNullOrEmpty(item.wDialCode)) && (!String.IsNullOrEmpty(item.wTel))) {
                                    _telList.Add(new TelItem() { wDialCode = item.wDialCode, wTel = item.wTel });
                                }
                            }
                            _result = _resultList.FirstOrDefault();
                            _rtn.wTelList = _telList;
                            _rtn.wAgentCodeIn = String.IsNullOrEmpty(_result.wAgentCodeIn) ? "" : _result.wAgentCodeIn;
                            _rtn.wTeamAgentCodeIn = String.IsNullOrEmpty(_result.wTeamAgentCode) ? "" : _result.wTeamAgentCode;
                            _rtn.wAgentType = String.IsNullOrEmpty(_result.wAgentType) ? "" : _result.wAgentType;
                            _rtn.wAgentCode_Display = String.IsNullOrEmpty(_result.wAgentCode_Display) ? "" : _result.wAgentCode_Display;
                            _rtn.wAgentCode = String.IsNullOrEmpty(_result.wAgentCode) ? "" : _result.wAgentCode;
                            _rtn.wAgentCode_old = String.IsNullOrEmpty(_result.wAgentCode_old) ? "" : _result.wAgentCode_old;
                            _rtn.wAgentLevel = _result.wAgentLevel;
                            _rtn.wAccountType = String.IsNullOrEmpty(_result.wAccountType) ? "" : _result.wAccountType;
                            _rtn.wCName = String.IsNullOrEmpty(_result.wCName) ? "" : _result.wCName;
                            _rtn.wEName = String.IsNullOrEmpty(_result.wEName) ? "" : _result.wEName;
                            _rtn.wPokerNickName = String.IsNullOrEmpty(_result.wPokerNickName) ? "" : _result.wPokerNickName;
                            _rtn.wSex = _result.wSex;
                            _rtn.wIDType = String.IsNullOrEmpty(_result.wIDType) ? "" : _result.wIDType;
                            _rtn.wIDNo = String.IsNullOrEmpty(_result.wIDNo) ? "" : _result.wIDNo;
                            _rtn.wBirthDate = _result.wBirthDate;
                            _rtn.wCreateDate = _result.wCreateDate;
                            _rtn.wUpdDt = _result.wUpdDt;
                            _rtn.wLocation = String.IsNullOrEmpty(_result.wLocation) ? "" : _result.wLocation;
                            _rtn.wLang1 = String.IsNullOrEmpty(_result.wLang1) ? "" : _result.wLang1;
                            _rtn.wIsActivatePoker = _result.wIsActivatePoker;
                            _rtn.wPhoto = String.IsNullOrEmpty(_result.wPhoto) ? "" : _result.wPhoto;
                        }

                        _rtn.wCode = _errCode ?? 0;
                        _rtn.wSuccess = _errCode == 0 ? true : false;
                        _rtn.wMessage = _errCode == 0 ? "" : _msg;
                    }
                } catch (Exception _ex) {
                    _rtn.wCode = 999;
                    _rtn.wSuccess = false;
                    _rtn.wMessage = _ex.Message;
                }
            }

            Logging("get_agent_profile", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rtn), _errCode == 0 ? 200 : 400, 0);
            return _rtn;
        }

        //1.2 get_team
        public GetTeamRp GetTeam() {
            string _msg = "";
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;

            GetTeamRp _rtn = new GetTeamRp();
            List<TeamItem> _teamList = new List<TeamItem>();
            _rtn.wDatetime = DateTime.UtcNow;
            try {
                using (POKERDataContext _dc = new POKERDataContext(__csMary)) {
                    List<POKER_GetTeamResult> _resultList = _dc.POKER_GetTeam().ToList();
                    if (_resultList.Count() > 0) {
                        foreach (POKER_GetTeamResult item in _resultList) {
                            _teamList.Add(new TeamItem {
                                wTeamAgentCodeIn = item.wTeamAgentCodeIn,
                                wCName = item.wCName,
                                wEName = item.wEName,
                                wPokerNickName = item.wPokerNickName,
                                wPhoto = item.wPhoto
                            });
                        }
                    }
                    _rtn.wLst = _teamList.Count() > 0 ? _teamList : null;
                    _rtn.wCode = _errCode ?? 0;
                    _rtn.wSuccess = _errCode == 0 ? true : false;
                    _rtn.wMessage = _errCode == 0 ? "" : _msg;
                }
            } catch (Exception _ex) {
                _rtn.wCode = 999;
                _rtn.wSuccess = false;
                _rtn.wMessage = _ex.Message;
            }

            Logging("get_team", _now, string.Empty, JsonConvert.SerializeObject(_rtn), _errCode == 0 ? 200 : 400, 0);
            return _rtn;
        }

        //1.3 get_team_agent_list
        public GetTeamAgentListRp GetTeamAgentList(GetTeamAgentListRt pRt) {
            string _msg = "";
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            GetTeamAgentListRp _rtn = new GetTeamAgentListRp();
            List<TeamAgentItem> _teamAgentList = new List<TeamAgentItem>();
            _rtn.wDatetime = DateTime.UtcNow;
            if (string.IsNullOrEmpty(pRt.pAgentCodeIn)) {
                _rtn.wCode = 991;
                _rtn.wSuccess = false;
                _rtn.wMessage = __errorLst.GetErrorMsgByCode(_rtn.wCode.ToString());
            } else {
                try {
                    using (POKERDataContext _dc = new POKERDataContext(__csMary)) {
                        List<POKER_GetTeamAgentListResult> _resultList = _dc.POKER_GetTeamAgentList(pRt.pAgentCodeIn).ToList();
                        if (_resultList.Count() > 0) {
                            foreach (POKER_GetTeamAgentListResult item in _resultList) {
                                _teamAgentList.Add(new TeamAgentItem {
                                    wAgentCodeIn = item.wAgentCodeIn,
                                    wCName = item.wCName,
                                    wEName = item.wEName,
                                    wPokerNickName = item.wPokerNickName,
                                    wAgentLevel = item.wAgentLevel
                                });
                            }
                        }
                        _rtn.wLst = _teamAgentList.Count() > 0 ? _teamAgentList : null;
                        _rtn.wCode = _errCode ?? 0;
                        _rtn.wSuccess = _errCode == 0 ? true : false;
                        _rtn.wMessage = _errCode == 0 ? "" : _msg;
                    }
                } catch (Exception _ex) {
                    _rtn.wCode = 999;
                    _rtn.wSuccess = false;
                    _rtn.wMessage = _ex.Message;
                }
            }

            Logging("get_team", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rtn), _errCode == 0 ? 200 : 400, 0);
            return _rtn;
        }

        //1.4 get_poker_tran_lst
        public GetPokerTranLstRp GetPokerTranLst(GetPokerTranLstRt pRt) {
            string _msg = "";
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            GetPokerTranLstRp _rtn = new GetPokerTranLstRp();
            List<PokerTranItem> _pokerTranList = new List<PokerTranItem>();
            _rtn.wDatetime = DateTime.UtcNow;

            try {
                using (POKERDataContext _dc = new POKERDataContext(__cs)) {
                    List<GetPokerTranLstResult> _resultList = _dc.GetPokerTranLst(pRt.pAgentCodeIn, "", pRt.pCompNo, pRt.pCageCodeIn, pRt.pFromPokerDate, pRt.pToPokerDate, "", "OPEN,PENDING", "").ToList();
                    if (_resultList.Count() > 0) {


                        foreach (GetPokerTranLstResult item in _resultList) {

                            item.AgentRecStage = item.PokerTranAgentRollStatus != null ? (item.PokerTranAgentRollStatus == 'A' ? "ACTIVE" : "TERM") : item.AgentRecStage;
                            _pokerTranList.Add(new PokerTranItem {
                                PokaiAppRID = item.PokaiAppRID,
                                RefNo = item.RefNo,
                                CompetitionRID = item.CompetitionRID,
                                CompNo = item.CompNo,
                                CompCName = item.CompCName,
                                CompEName = item.CompEName,
                                CageCodeIn = item.CageCodeIn,
                                TableCName = item.TableCName,
                                TimeZone = item.TimeZone,
                                TableRID = item.TableRID,
                                Location = item.Location,
                                CurrCode = item.CurrCode,
                                PokerDate = item.PokerDate,
                                StartDT = item.GameType == "open_area" ? item.PokerDate : item.StartDT,
                                EndDT = item.EndDT ?? DateTime.MaxValue,
                                BigBlind = item.BigBlind,
                                SmallBlind = item.SmallBlind,
                                MinCapital = item.MinCapital,
                                EntryFee = item.EntryFee,
                                RecStage = Convert.ToString(__mapping.ReturnToPokerOption("RecStage", item.RecStage, "PokerTran")),
                                RecStage2 = Convert.ToString(__mapping.ReturnToPokerOption("RecStage2", item.RecStage, "PokerTran")),
                                MinPlayer = item.MinPlayer,
                                MaxPlayer = item.MaxPlayer,
                                PrivacyJoin = Convert.ToString(__mapping.ReturnToPokerOption("PrivacyJoin", item.PrivacyJoin, "PokerTran")),
                                PrivacyView = Convert.ToString(__mapping.ReturnToPokerOption("PrivacyView", item.PrivacyView, "PokerTran")),
                                Remark = item.Remark,
                                CrtByCName = item.CrtByCName,
                                CrtTimestamp = item.CrtTimestamp,
                                UpdBy = item.UpdBy,
                                UpdByCName = item.UpdByCName,
                                UpdDT = item.UpdDT,
                                AgentCodeIn = item.AgentCodeIn,
                                AgentRecStage = Convert.ToString(__mapping.ReturnToPokerOption("RecStage", item.AgentRecStage, "PokerTranAgent")),
                                TableType = item.TableType,
                                GameType = item.GameType
                            });
                        }
                    }
                    _rtn.wLst = _pokerTranList.Count() > 0 ? _pokerTranList : null;
                    _rtn.wCode = _errCode ?? 0;
                    _rtn.wSuccess = _errCode == 0 ? true : false;
                    _rtn.wMessage = _errCode == 0 ? "" : _msg;
                }
            } catch (Exception _ex) {
                _rtn.wCode = 999;
                _rtn.wSuccess = false;
                _rtn.wMessage = _ex.Message;
            }

            Logging("get_poker_tran_lst", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rtn), _errCode == 0 ? 200 : 400, 0);
            return _rtn;
        }

        //1.5 get_poker_tran_agent_lst
        public GetPokerTranAgentLstRp GetPokerTranAgentLst(GetPokerTranAgentLstRt pRt) {
            GetPokerTranAgentLstRp _rtn = new GetPokerTranAgentLstRp();
            List<PokerTranAgentByTableRidItem> _pokerTranAgentList = new List<PokerTranAgentByTableRidItem>();

            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            _rtn.code = "0";
            _rtn.msg = string.Empty;
            if (pRt.PokaiAppRID == null && pRt.TableCodeIn == 0 && pRt.CompNo == 0) {
                _rtn.code = "992";
                _rtn.msg = __errorLst.GetErrorMsgByCode(_rtn.code);
            } else {
                try {
                    using (POKERDataContext _dc = new POKERDataContext(__cs)) {
                        List<GetPokerTranAgentLstResult> _resultLst = _dc.GetPokerTranAgentLst(pRt.PokaiAppRID, 0, pRt.TableCodeIn, pRt.CompNo, pRt.CageCodeIn, pRt.ShowLeavePlayer == null ? true : pRt.ShowLeavePlayer, pRt.ShowReservePlayer == null ? false : pRt.ShowReservePlayer).ToList();
                        List<GetPokerTranAgentCapitalLstResult> _resultChipAmtLst = _dc.GetPokerTranAgentCapitalLst(pRt.PokaiAppRID, 0, pRt.TableCodeIn, pRt.CompNo).ToList();
                        if (_resultLst.Count() > 0) {
                            foreach (GetPokerTranAgentLstResult item in _resultLst) {
                                List<AmtItem> _tmpChipAmtLst = new List<AmtItem>();
                                List<AmtItem> _tmpTableChipAmtLst = new List<AmtItem>();
                                if (_resultChipAmtLst.Where(q => q.AgentCodeIn == item.AgentCodeIn && q.PokerTranAgentRollRID == item.PokerTranAgentRollRID).ToList().Count() > 0) {
                                    foreach (GetPokerTranAgentCapitalLstResult _AmtItem in _resultChipAmtLst) {
                                        if (_AmtItem.RecType == "CAPITAL" && _AmtItem.PokerTranAgentRollRID == item.PokerTranAgentRollRID) {
                                            _tmpChipAmtLst.Add(new AmtItem {
                                                PokerAgentRollCapitalRID = _AmtItem.PokerAgentRollCapitalRID,
                                                SeqNo = _AmtItem.SeqNo,
                                                CrtDate = ((DateTime)_AmtItem.CrtDate).ToString("yyyy-MM-dd"),
                                                Type = _AmtItem.AmtType,
                                                Amount = _AmtItem.Amt,
                                                LeaveAction = _AmtItem.LeaveAction,
                                                VoidBy = _AmtItem.VoidBy,
                                                VoidDT = _AmtItem.VoidDT

                                            });
                                        } else if (_AmtItem.RecType == "LEAVE" && _AmtItem.PokerTranAgentRollRID == item.PokerTranAgentRollRID) {
                                            _tmpTableChipAmtLst.Add(new AmtItem {
                                                PokerAgentRollCapitalRID = _AmtItem.PokerAgentRollCapitalRID,
                                                SeqNo = _AmtItem.SeqNo,
                                                CrtDate = ((DateTime)_AmtItem.CrtDate).ToString("yyyy-MM-dd"),
                                                Type = _AmtItem.AmtType,
                                                Amount = _AmtItem.Amt,
                                                LeaveAction = _AmtItem.LeaveAction,
                                                VoidBy = _AmtItem.VoidBy,
                                                VoidDT = _AmtItem.VoidDT
                                            });
                                        }
                                    }
                                }
                                decimal ChipAmt = _tmpChipAmtLst.Select(a => a.Amount).Sum().GetValueOrDefault(0);
                                decimal TableChipAmt = _tmpTableChipAmtLst.Select(a => a.Amount).Sum().GetValueOrDefault(0);

                                // decimal TableChipAmt = ChipAmt - LeaveAmt;
                                //  decimal WinLoss = LeaveAmt - ChipAmt;
                                string __convertRecStage = string.Empty;
                                if (item.PokerTranAgentRollStatus.ToString() == "A") {
                                    __convertRecStage = "ACTIVE";
                                } else if ((item.PokerTranAgentRollStatus == null || item.PokerTranAgentRollStatus.ToString() == "T") && item.RecStage == "ACTIVE") {
                                    __convertRecStage = "PENDING";
                                } else {
                                    __convertRecStage = item.RecStage;
                                }

                                _pokerTranAgentList.Add(new PokerTranAgentByTableRidItem {
                                    RowNum = item.RowNum,
                                    PokerTranAgentRollRID = item.PokerTranAgentRollRID,
                                    PokerAgentRollRID = item.PokerAgentRollRID,
                                    RoomCName = item.RoomCName,
                                    RoomEName = item.RoomEName,
                                    TableCName = item.TableCName,
                                    TableEName = item.TableEName,
                                    TableRID = item.TableRID,
                                    PokerTranRID = item.PokerTranRID,
                                    PokaiAppRID = item.PokaiAppRID,
                                    AgentCodeIn = item.AgentCodeIn,
                                    IVRAgentCodeIn = item.AuthAgentCodeIn,
                                    AgentCode_Display = item.AgentCode_Display + item.CardCode,
                                    AgentCodeDisplay = item.AgentCode_Display + item.CardCode,
                                    Agent_CName = item.Agent_CName,
                                    AgentCName = item.Agent_CName,
                                    CustNameDisplay = item.PlayType == "AGENT" ? (item.CustCName + (string.IsNullOrEmpty(item.CustNickName) ? "" : " (" + item.CustNickName + ")")) :
                                                                                item.Agent_CName + (string.IsNullOrEmpty(item.Agent_NickName) ? "" : " (" + item.Agent_NickName + ")"),
                                    Agent_NickName = item.Agent_NickName,
                                    AgentNickName = item.Agent_NickName,
                                    PokerNickName = item.PokerNickName,
                                    AuthAgentCodeIn = item.AuthAgentCodeIn,
                                    AuthAgentCode_Display = item.AuthAgentCode_Display,
                                    AuthAgent_CName = item.AuthAgent_CName,
                                    AuthAgent_NickName = item.AuthAgent_NickName,
                                    CapitalAmt = item.CapitalAmt,
                                    ChipAmtLst = _tmpChipAmtLst,
                                    ChipAmt = ChipAmt,//item.ChipAmt,
                                    PendingAmount = item.PendingAmount,
                                    TableChipAmtLst = _tmpTableChipAmtLst,
                                    TableChipAmt = TableChipAmt,// item.TableChipAmt,
                                    WinLossAmt = item.WinLossAmt,
                                    SysRemark = item.SysRemark,
                                    SMSRemark = item.SMSRemark,
                                    StartDT = item.StartDT,
                                    EndDT = item.EndDT,
                                    PokerTranAgentRollStatus = item.PokerTranAgentRollStatus,
                                    RecStage = Convert.ToString(__mapping.ReturnToPokerOption("RecStage", __convertRecStage, "PokerTranAgent")),
                                    UpdByCName = item.UpdByCName,
                                    UpdDT = item.UpdDT,
                                    CompCommRate = item.CompCommRate,
                                    AgentCommRate = item.AgentCommRate,
                                    IsOwner = Convert.ToChar(__mapping.ReturnToPokerOption("IsOwner", item.IsOwner.ToString(), "PokerTranAgent")),
                                    CrtTimestamp = item.CrtTimestamp,
                                    CrtByCName = item.CrtByCName,
                                    HaveIVR = "N",
                                    AccountType = item.AccountType,
                                    isReservePlayer = item.isReservePlayer.ToString(),
                                    PokerReserveRID = item.PokerReserveRID ?? 0,
                                    CardCode = item.CardCode,
                                    PlayType = item.PlayType,
                                    CustType = item.CustType,
                                    CustRid = item.CustRid ?? 0,
                                    CustCName = item.CustCName,
                                    CustNickName = item.CustNickName
                                });
                            }
                        }
                        _rtn.wLst = _pokerTranAgentList;
                        _rtn.code = _errCode.ToString();
                        _rtn.msg = _errMsg;
                    }
                } catch (Exception _ex) {
                    _rtn.code = "999";
                    _rtn.msg = _ex.Message;
                }
            }

            Logging("get_poker_tran_agent_lst", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rtn), _errCode == 0 ? 200 : 400, 0);
            return _rtn;
        }

        //1.6 get_poker_tran_dtl
        public GetPokerTranDtlRp GetPokerTranDtl(GetPokerTranDtlRt pRt) {
            string _msg = "";
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            GetPokerTranDtlRp _rtn = new GetPokerTranDtlRp();
            //List<PokerTranAgentItem> _pokerTranAgentList = new List<PokerTranAgentItem>();
            List<PokerTranAgentItem> _pokerTranAgentList = new List<PokerTranAgentItem>();
            List<PokerInsuranceTranItem> _pokerInsuranceTranList = new List<PokerInsuranceTranItem>();
            List<PokerInsuranceRatioItem> _pokerInsuranceRatioList = new List<PokerInsuranceRatioItem>();
            _rtn.wDatetime = DateTime.UtcNow;
            if (string.IsNullOrEmpty(pRt.PokaiAppRID)) {
                _rtn.wCode = 993;
                _rtn.wSuccess = false;
                _rtn.wMessage = __errorLst.GetErrorMsgByCode(_rtn.wCode.ToString());
            } else {
                try {
                    using (POKERDataContext _dc = new POKERDataContext(__cs)) {
                        GetPokerTran_ByRowIDResult _result = _dc.GetPokerTran_ByRowID(pRt.PokaiAppRID, 0).ToList().FirstOrDefault();
                        List<GetPokerTranAgentLstResult> _resultLst = _dc.GetPokerTranAgentLst(pRt.PokaiAppRID, 0, 0, 0, "", true, true).ToList();
                        //  List<GetPokerInsuranceTranResult> _resultLst1 = _dc.GetPokerInsuranceTran(pRt.PokaiAppRID, 0).ToList();
                        //  List<GetPokerInsuranceRatioResult> _resultLst2 = _dc.GetPokerInsuranceRatio(pRt.PokaiAppRID, 0, 0, "").ToList();
                        if (_result != null) {
                            _rtn.PokaiAppRID = _result.PokaiAppRID;
                            _rtn.CompetitionRID = _result.CompetitionRID;
                            _rtn.RefNo = _result.RefNo;
                            _rtn.CompNo = _result.CompNo;
                            _rtn.CompCName = String.IsNullOrEmpty(_result.CompCName) ? "" : _result.CompCName;
                            _rtn.CompEName = String.IsNullOrEmpty(_result.CompEName) ? "" : _result.CompEName;
                            _rtn.CageCodeIn = String.IsNullOrEmpty(_result.CageCodeIn) ? "" : _result.CageCodeIn;
                            _rtn.TableID = _result.TableRID;
                            _rtn.TableCName = String.IsNullOrEmpty(_result.TableCName) ? "" : _result.TableCName;
                            _rtn.CurrCode = String.IsNullOrEmpty(_result.CurrCode) ? "" : _result.CurrCode;
                            _rtn.PokerDate = _result.PokerDate;
                            _rtn.StartDT = _result.GameType == "open_area" ? DateTime.MinValue : _result.StartDT;
                            //     _result.StartDT == null ? DateTime.MinValue : _result.StartDT;
                            _rtn.EndDT = _result.EndDT ?? DateTime.MaxValue;
                            _rtn.BigBlind = _result.BigBlind;
                            _rtn.SmallBlind = _result.SmallBlind;
                            _rtn.MinCapital = _result.MinCapital;
                            _rtn.EntryFee = _result.EntryFee;
                            _rtn.RecStage = Convert.ToString(__mapping.ReturnToPokerOption("RecStage", _result.RecStage, "PokerTran"));
                            _rtn.RecStage2 = Convert.ToString(__mapping.ReturnToPokerOption("RecStage2", _result.RecStage, "PokerTran"));
                            _rtn.MinPlayer = _result.MinPlayer;
                            _rtn.MaxPlayer = _result.MaxPlayer;
                            _rtn.PrivacyJoin = Convert.ToString(__mapping.ReturnToPokerOption("PrivacyJoin", _result.PrivacyJoin, "PokerTran"));
                            _rtn.PrivacyView = Convert.ToString(__mapping.ReturnToPokerOption("PrivacyView", _result.PrivacyView, "PokerTran"));
                            _rtn.Remark = String.IsNullOrEmpty(_result.Remark) ? "" : _result.Remark;
                            _rtn.CrtByCName = String.IsNullOrEmpty(_result.CrtByCName) ? "" : _result.CrtByCName;
                            _rtn.CrtTimestamp = _result.CrtTimestamp;
                            _rtn.UpdByCName = String.IsNullOrEmpty(_result.UpdByCName) ? "" : _result.UpdByCName;
                            _rtn.UpdDT = _result.UpdDT;
                            _rtn.TableType = _result.TableType;
                            _rtn.GameType = _result.GameType;
                        }
                        if (_resultLst.Count() > 0) {
                            foreach (GetPokerTranAgentLstResult item in _resultLst) {
                                item.RecStage = item.PokerTranAgentRollStatus != null ? (item.PokerTranAgentRollStatus == 'A' ? "ACTIVE" : "TERM") : item.RecStage;


                                _pokerTranAgentList.Add(new PokerTranAgentItem {
                                    PokerTranAgentRollRID = item.PokerTranAgentRollRID,
                                    PokerAgentRollRID = item.PokerAgentRollRID,
                                    PokaiAppRID = item.PokaiAppRID ?? "",
                                    AgentCodeIn = item.AgentCodeIn,
                                    AgentCodeDisplay = item.AgentCode_Display,
                                    AgentCName = item.Agent_CName,
                                    PokerNickName = item.PokerNickName,
                                    CapitalAmt = item.CapitalAmt,
                                    ChipAmt = item.ChipAmt,
                                    PendingAmt = item.PendingAmount ?? 0,
                                    TableChipAmt = item.TableChipAmt,
                                    WinLossAmt = item.WinLossAmt,
                                    StartDT = item.StartDT,
                                    EndDT = item.EndDT ?? DateTime.MaxValue,
                                    RecStage = Convert.ToString(__mapping.ReturnToPokerOption("RecStage", item.RecStage, "PokerTranAgent")),
                                    UpdByCName = item.UpdByCName,
                                    UpdDT = item.UpdDT,
                                    CompCommRate = item.CompCommRate,
                                    AgentCommRate = item.AgentCommRate,
                                    IsOwner = Convert.ToChar(__mapping.ReturnToPokerOption("IsOwner", item.IsOwner.ToString(), "PokerTranAgent")),
                                    CrtTimestamp = item.CrtTimestamp,
                                    CrtByCName = item.CrtByCName,
                                    isReservePlayer = item.isReservePlayer.ToString(),
                                    PokerReserveRID = item.PokerReserveRID ?? 0,
                                    PokerTranAgentRollStatus = item.PokerTranAgentRollStatus,
                                    CustNickName = item.CustNickName,
                                    CustPhoto = item.CustPhoto,
                                    PokerCentreRID = item.PokerCentreRID ?? 0,
                                    tel = item.Tel
                                });
                            }
                        }

                        _rtn.PlayList = _pokerTranAgentList.Count() > 0 ? _pokerTranAgentList : null;
                        //_rtn.InsuranceTranList = _pokerInsuranceTranList.Count() > 0 ? _pokerInsuranceTranList : null;
                        _rtn.wCode = _errCode ?? 0;
                        _rtn.wSuccess = _errCode == 0 ? true : false;
                        _rtn.wMessage = _errCode == 0 ? "" : _msg;
                    }
                } catch (Exception _ex) {
                    _rtn.wCode = 999;
                    _rtn.wSuccess = false;
                    _rtn.wMessage = _ex.Message;
                }
            }

            Logging("get_poker_tran_dtl", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rtn), _errCode == 0 ? 200 : 400, 0);
            return _rtn;
        }

        //1.7 get_comp
        public GetCompRp GetComp() {
            GetCompRp _rp = new GetCompRp();
            List<CompItem> _compList = new List<CompItem>();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            _rp.code = "0";
            _rp.msg = string.Empty;
            try {
                using (POKERDataContext _dc = new POKERDataContext(__csMary)) {
                    _dc.CommandTimeout = 45;
                    List<POKER_GetCompResult> _lst = new List<POKER_GetCompResult>();
                    _lst = _dc.POKER_GetComp().ToList();
                    _rp.code = _errCode.ToString();
                    _rp.msg = _errMsg;
                    if (_lst.Any() && _errCode == 0) {
                        foreach (POKER_GetCompResult item in _lst) {
                            _compList.Add(new CompItem {
                                CageCodeIn = item.CageCodeIn,
                                CageCName = item.CageCName,
                                CageEName = item.CageEName,
                                TableRowID = item.TableRowID,
                                TableCName = item.TableCName,
                                TableEName = item.TableEName,
                                LocationCName = item.LocationCName,
                                LocationEName = item.LocationEName,
                                CompNo = item.CompNo
                            });
                        }
                        _rp.CompList = _compList;
                    }
                }
            } catch (Exception _ex) {
                _rp.code = "999";
                _rp.msg = _ex.Message;
            }

            Logging("get_comp", _now, string.Empty, JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0);
            return _rp;
        }


        //1.8  set_process_poker_tran
        public ResponseBaseModel SetProcessPokerTran(SetProcessPokerTranPokerRt pRt) {
            ResponseBaseModel _rp = new ResponseBaseModel();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            long? _returnPokerTranRID = 0;
            if (string.IsNullOrEmpty(pRt.CageCodeIn) /*|| pRt.TableRID == 0*/) {
                _rp.code = "994";
                _rp.msg = __errorLst.GetErrorMsgByCode(_rp.code);
            } else {
                try {
                    using (POKERDataContext _dc = new POKERDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        XElement pXMLPoker = null;
                        XElement pXMLPlayer = null;
                        SetProcessPokerTranPokerItem __pokerTran = new SetProcessPokerTranPokerItem();
                        List<SetProcessPokerTranPokerItem> __pokerTranList = new List<SetProcessPokerTranPokerItem>();
                        if (pRt != null) {
                            __pokerTran.PokaiAppRID = pRt.PokaiAppRID;
                            __pokerTran.CompetitionRID = pRt.CompetitionRID;
                            __pokerTran.CageCodeIn = pRt.CageCodeIn;
                            __pokerTran.TableRID = pRt.TableRID;
                            __pokerTran.CurrCode = pRt.CurrCode;
                            __pokerTran.PokerDate = pRt.PokerDate;
                            __pokerTran.StartDT = pRt.StartDT;
                            __pokerTran.EndDT = pRt.EndDT;
                            __pokerTran.MinCapital = pRt.MinCapital;
                            __pokerTran.EntryFee = pRt.EntryFee;
                            __pokerTran.SmallBlind = pRt.SmallBlind;
                            __pokerTran.BigBlind = pRt.BigBlind;
                            __pokerTran.MinPlayer = pRt.MinPlayer;
                            __pokerTran.MaxPlayer = pRt.MaxPlayer;
                            __pokerTran.RecStage = "OPEN";//Convert.ToString(__mapping.ReturnToSunerpOption("RecStage", "RecStage2", pRt.RecStage, pRt.RecStage2, "PokerTran"));
                            __pokerTran.GameType = pRt.GameType;
                            __pokerTran.PrivacyJoin = Convert.ToString(__mapping.ReturnToSunerpOption("PrivacyJoin", pRt.PrivacyJoin, "PokerTran"));
                            __pokerTran.PrivacyView = Convert.ToString(__mapping.ReturnToSunerpOption("PrivacyView", pRt.PrivacyView, "PokerTran"));
                            __pokerTran.CrtTimestamp = pRt.CrtTimestamp;
                            __pokerTran.UpdDT = pRt.UpdDT;
                            __pokerTran.TableType = pRt.TableType;

                            __pokerTranList.Add(__pokerTran);
                            string _pXMLPokerStr = Transform.ToXML<SetProcessPokerTranPokerItem>(__pokerTranList).InnerXml;
                            pXMLPoker = XElement.Parse(_pXMLPokerStr);
                        }
                        if (pRt.PokerTranPlayer != null) {
                            string _pXMLPlayerStr = Transform.ToXML<SetProcessPokerTranPlayerItem>(pRt.PokerTranPlayer).InnerXml;
                            pXMLPlayer = XElement.Parse(_pXMLPlayerStr);
                        }
                        List<SetProcessPokerTranResult> _lst = new List<SetProcessPokerTranResult>();
                        _lst = _dc.SetProcessPokerTran(pXMLPoker, pXMLPlayer, 0, 0, null, ref _errCode, ref _errMsg, ref _returnPokerTranRID).ToList();
                        _rp.code = _errCode.ToString();
                        _rp.msg = _errMsg;
                    }
                } catch (Exception _ex) {
                    _rp.code = "999";
                    _rp.msg = _ex.Message;
                }
            }

            Logging("set_process_poker_tran", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0);
            return _rp;
        }


        ////2.0 gen_insurance_ratio
        //public GenInsuranceRationRp GenInsuranceRatio(GenInsuranceRationRt pRt) {
        //    GenInsuranceRationRp _rp = new GenInsuranceRationRp();
        //    List<InsuranceRatioItem> _insuranceRatioList = new List<InsuranceRatioItem>();
        //    DateTime _now = DateTime.UtcNow;
        //    int? _errCode = 0;
        //    string _errMsg = string.Empty;
        //    _rp.code = "0";
        //    _rp.msg = string.Empty;
        //    if (string.IsNullOrEmpty(pRt.PokaiAppRID)) {
        //        _rp.code = "995";
        //        _rp.msg = __errorLst.GetErrorMsgByCode(_rp.code);
        //    } else {
        //        try {
        //            using (POKERDataContext _dc = new POKERDataContext(__cs)) {
        //                _dc.CommandTimeout = 45;
        //                List<GenPokerInsuranceRatioResult> _lst = new List<GenPokerInsuranceRatioResult>();
        //                _lst = _dc.GenPokerInsuranceRatio(0, pRt.PokaiAppRID).ToList();
        //                _rp.code = _errCode.ToString();
        //                _rp.msg = _errMsg;
        //                if (_lst.Any() && _errCode == 0) {
        //                    foreach (GenPokerInsuranceRatioResult item in _lst) {
        //                        _insuranceRatioList.Add(new InsuranceRatioItem {
        //                            AgentCodeIn = item.AgentCodeIn,
        //                            AgentCode_Display = item.AgentCode_Display,
        //                            Agent_CName = item.AgentCName,
        //                            Agent_NickName = item.AgentNickName,
        //                            PokerNickName = item.AgentPokerNickName,
        //                            Ratio = item.Ratio
        //                        });
        //                    }
        //                    _rp.InsuranceRatioList = _insuranceRatioList;
        //                }
        //            }
        //        } catch (Exception _ex) {
        //            _rp.code = "999";
        //            _rp.msg = _ex.Message;
        //        }
        //    }

        //    Logging("gen_insurance_ratio", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0);
        //    return _rp;
        //}

        //2.9 set_poker_insurance_settlement
        //2.2 set_poker_tran_agent_leave
        //2.1 set_poker_tran_settlement
        public ResponseBaseModel SetPokerSettlement(SetPokerSettlementRt pRt, string pApiName) {
            ResponseBaseModel _rp = new ResponseBaseModel();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            if (pRt.PokaiAppRID == "") {
                _rp.code = "995";
                _rp.msg = __errorLst.GetErrorMsgByCode(_rp.code);
            } else {
                try {
                    using (POKERDataContext _dc = new POKERDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        GetUserInfoByActionCodeRt _actionCodeRt = new GetUserInfoByActionCodeRt();
                        GetUserInfoByActionCodeRp _actionRp = new GetUserInfoByActionCodeRp();
                        _actionCodeRt.pActionCode = pRt.ActionCode;
                        _actionRp = GetUserInfoByActionCode(_actionCodeRt);

                        if (_actionRp.UserRID != 0) {
                            pRt.UpdBy = _actionRp.UserRID;
                            //  XElement pXMLPokerInsTranList = null;
                            XElement pXMLPokerInsRatioList = null;
                            string _pXMLPokerInsRatioListStr = "";
                            if (pRt.PokerInsRatioList != null) {
                                _pXMLPokerInsRatioListStr = Transform.ToXML<poker_ins_ratio_list>(pRt.PokerInsRatioList).InnerXml;
                                pXMLPokerInsRatioList = XElement.Parse(_pXMLPokerInsRatioListStr);
                            }
                            XElement pXMLPokerAgentList = null;
                            string _pXMLPokerAgentListStr = "";
                            if (pRt.AgentList != null) {
                                foreach (agent_list agentData in pRt.AgentList) {
                                    agentData.RecStage = Convert.ToString(__mapping.ReturnToSunerpOption("RecStage", agentData.RecStage, "PokerTranAgent"));
                                }

                                _pXMLPokerAgentListStr = Transform.ToXML<agent_list>(pRt.AgentList).InnerXml;
                                pXMLPokerAgentList = XElement.Parse(_pXMLPokerAgentListStr);
                            }


                            List<SetProcessPokerSettlementResult> _lst = new List<SetProcessPokerSettlementResult>();
                            _lst = _dc.SetProcessPokerSettlement(0, pRt.PokaiAppRID, pRt.PokerInsTranRID, pRt.BalChipAmt, pXMLPokerAgentList, pXMLPokerInsRatioList, pRt.ActionType, 0, pRt.UpdBy, ref _errCode, ref _errMsg).ToList();
                            _rp.code = _errCode.ToString();
                            _rp.msg = _errMsg;
                        }
                    }
                } catch (Exception _ex) {
                    _rp.code = "999";
                    _rp.msg = _ex.Message;
                }
            }

            Logging(pApiName, _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0);
            return _rp;
        }

        ////2.3 set_poker_ins_ratio
        //public ResponseBaseModel SetPokerInsRatio(SetPokerInsRatioRt pRt) {
        //    ResponseBaseModel _rp = new ResponseBaseModel();
        //    DateTime _now = DateTime.UtcNow;
        //    int? _errCode = 0;
        //    string _errMsg = string.Empty;
        //    if (pRt.PokerInsTranRID == 0) {
        //        _rp.code = "996";
        //        _rp.msg = __errorLst.GetErrorMsgByCode(_rp.code);
        //    } else {
        //        try {
        //            using (POKERDataContext _dc = new POKERDataContext(__cs)) {
        //                _dc.CommandTimeout = 45;

        //                XElement pXMLPokerInsRatioList = null;
        //                string _pXMLPokerInsRatioListStr = Transform.ToXML<poker_ins_ratio_list>(pRt.PokerInsRatioList).InnerXml;
        //                pXMLPokerInsRatioList = XElement.Parse(_pXMLPokerInsRatioListStr);


        //                List<SetPokerInsRatioResult> _lst = new List<SetPokerInsRatioResult>();
        //                _lst = _dc.SetPokerInsRatio(pRt.PokerInsTranRID, pXMLPokerInsRatioList, 0, pRt.UpdBy, ref _errCode, ref _errMsg).ToList();
        //                _rp.code = _errCode.ToString();
        //                _rp.msg = _errMsg;
        //            }
        //        } catch (Exception _ex) {
        //            _rp.code = "999";
        //            _rp.msg = _ex.Message;
        //        }
        //    }
        //    Logging("set_poker_ins_ratio", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0);
        //    return _rp;
        //}


        //public ResponseBaseModel SetPokerTranAgentLeave(SetPokerSettlementRt pRt) {
        //    ResponseBaseModel _rp = new ResponseBaseModel();
        //    DateTime _now = DateTime.UtcNow;
        //    int? _errCode = 0;
        //    string _errMsg = string.Empty;
        //    try {
        //        using (POKERDataContext _dc = new POKERDataContext(__cs)) {
        //            _dc.CommandTimeout = 45;


        //            XElement pXMLPokerAgentList = null;
        //            string _pXMLPokerAgentListStr = Transform.ToXML<agent_list>(pRt.AgentList).InnerXml;
        //            pXMLPokerAgentList = XElement.Parse(_pXMLPokerAgentListStr);


        //            XElement pXMLPokerInsRatioList = null;
        //            //List<SetPokerAgentLeaveResult> _lst = new List<SetPokerAgentLeaveResult>();
        //            //_lst = _dc.SetPokerAgentLeave(0, pRt.PokaiAppRID, pXMLPokerAgentList, 10, pRt.UpdBy, ref _errCode, ref _errMsg).ToList();


        //            List<SetProcessPokerSettlementResult> _lst = new List<SetProcessPokerSettlementResult>();
        //            _lst = _dc.SetProcessPokerSettlement(0, pRt.PokaiAppRID, pRt.PokerInsTranRID, pRt.BalChipAmt, pXMLPokerAgentList, pXMLPokerInsRatioList, pRt.ActionType, 0, pRt.UpdBy, ref _errCode, ref _errMsg).ToList();

        //            _rp.code = _errCode.ToString();
        //            _rp.msg = _errMsg;
        //        }
        //    } catch (Exception _ex) {
        //        _rp.code = "999";
        //        _rp.msg = _ex.Message;
        //    }

        //    Logging("SetPokerTranAgentLeave", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0);
        //    return _rp;
        //}

        ////2.4 get_poker_ins_tran_dtl
        //public GetPokerInsTranDtlRp GetPokerInsTranDtl(GetPokerInsTranDtlRt pRt) {
        //    GetPokerInsTranDtlRp _rp = new GetPokerInsTranDtlRp();
        //    DateTime _now = DateTime.UtcNow;
        //    int? _errCode = 0;
        //    string _errMsg = string.Empty;
        //    _rp.code = "0";
        //    _rp.msg = string.Empty;
        //    if (string.IsNullOrEmpty(pRt.PokaiAppRID)) {
        //        _rp.code = "996";
        //        _rp.msg = __errorLst.GetErrorMsgByCode(_rp.code);
        //    } else {
        //        try {
        //            using (POKERDataContext _dc = new POKERDataContext(__cs)) {
        //                _dc.CommandTimeout = 45;
        //                GetPokerInsuranceTranDtlResult _result = new GetPokerInsuranceTranDtlResult();
        //                _result = _dc.GetPokerInsuranceTranDtl(pRt.PokaiAppRID, 0, pRt.AgentCodeIn, "A").ToList().FirstOrDefault();
        //                List<InsuranceRatioItem> _insRatioLst = new List<InsuranceRatioItem>();
        //                List<GetPokerInsuranceRatioResult> _lst = new List<GetPokerInsuranceRatioResult>();
        //                _lst = _dc.GetPokerInsuranceRatio(pRt.PokaiAppRID, 0, 0, "A").ToList();

        //                _rp.code = _errCode.ToString();
        //                _rp.msg = _errMsg;

        //                if (_result != null) {
        //                    _rp = _result.CastWithPropertyNames<GetPokerInsTranDtlRp>();
        //                    _rp.PokerInsTranDtlRID = _result.RowID;
        //                }
        //                foreach (GetPokerInsuranceRatioResult item in _lst) {
        //                    _insRatioLst.Add(new InsuranceRatioItem {
        //                        AgentCodeIn = item.AgentCodeIn,
        //                        AgentCode_Display = item.AgentCode_Display,
        //                        Agent_CName = item.Agent_CName,
        //                        Agent_NickName = item.Agent_NickName,
        //                        PokerNickName = item.PokerNickName,
        //                        Ratio = item.Ratio,
        //                    });
        //                }
        //                _rp.InsuranceRatioList = _insRatioLst;
        //            }
        //        } catch (Exception _ex) {
        //            _rp.code = "999";
        //            _rp.msg = _ex.Message;
        //        }

        //    }

        //    Logging("get_poker_ins_tran_dtl", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0);
        //    return _rp;
        //}

        ////2.5 get_poker_ins_tran_edit
        //public GetPokerInsTranEditRp GetPokerInsTranEdit(GetPokerInsTranEditRt pRt) {
        //    GetPokerInsTranEditRp _rp = new GetPokerInsTranEditRp();
        //    _rp.code = "0";
        //    _rp.msg = string.Empty;
        //    DateTime _now = DateTime.UtcNow;
        //    int? _errCode = 0;
        //    string _errMsg = string.Empty;
        //    _rp.msg = string.Empty;
        //    if (string.IsNullOrEmpty(pRt.PokaiAppRID)) {
        //        _rp.code = "995";
        //        _rp.msg = __errorLst.GetErrorMsgByCode(_rp.code);
        //    } else {
        //        try {
        //            using (POKERDataContext _dc = new POKERDataContext(__cs)) {
        //                _dc.CommandTimeout = 45;
        //                GetPokerInsuranceTran_ByInsTranRIDResult _result = new GetPokerInsuranceTran_ByInsTranRIDResult();
        //                _result = _dc.GetPokerInsuranceTran_ByInsTranRID(pRt.PokaiAppRID, 0).ToList().FirstOrDefault();
        //                List<InsuranceRatioItem> _insRatioLst = new List<InsuranceRatioItem>();
        //                //List<GenPokerInsuranceRatioResult> _lst = new List<GenPokerInsuranceRatioResult>();
        //                //_lst = _dc.GenPokerInsuranceRatio(0, pRt.PokaiAppRID).ToList();
        //                List<GetPokerInsuranceRatioResult> _lst = new List<GetPokerInsuranceRatioResult>();
        //                _lst = _dc.GetPokerInsuranceRatio(pRt.PokaiAppRID, 0, 0, "A").ToList();
        //                _lst = _dc.GetPokerInsuranceRatio(pRt.PokaiAppRID, 0, _result.RowID, "A").ToList();

        //                if (_result != null) {
        //                    _rp.RowID = _result.RowID;
        //                    _rp.SeqNo = _result.SeqNo;
        //                    _rp.CapitalChipAmt = _result.CapitalChipAmt;
        //                    _rp.SysBalChipAmt = _result.SysBalChipAmt;
        //                    _rp.BalChipAmt = _result.BalChipAmt;
        //                    _rp.WinLossAmt = _result.WinLossAmt;
        //                    _rp.StartDT = _result.StartDT == null ? DateTime.MinValue : _result.StartDT;
        //                    _rp.EndDT = _result.EndDT == null ? DateTime.MaxValue : _result.EndDT;
        //                    _rp.RecStatus = _result.RecStatus;
        //                    _rp.UpdByCName = _result.UpdByCName;
        //                    _rp.UpdDT = _result.UpdDT;
        //                    foreach (GetPokerInsuranceRatioResult item in _lst) {
        //                        _insRatioLst.Add(new InsuranceRatioItem {
        //                            AgentCodeIn = item.AgentCodeIn,
        //                            AgentCode_Display = item.AgentCode_Display,
        //                            Agent_CName = item.Agent_CName,
        //                            Agent_NickName = item.Agent_NickName,
        //                            PokerNickName = item.PokerNickName,
        //                            Ratio = item.Ratio,
        //                        });
        //                    }
        //                    _rp.InsuranceRatioList = _insRatioLst;
        //                }
        //            }
        //        } catch (Exception _ex) {
        //            _rp.code = "999";
        //            _rp.msg = _ex.Message;
        //        }
        //    }

        //    Logging("get_poker_ins_tran_edit", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0);
        //    return _rp;
        //}

        ////2.7 set_poker_ins_tran_dtl
        //public ResponseBaseModel SetPokerInsTranDtl(SetPokerInsTranDtlRt pRt) {
        //    ResponseBaseModel _rp = new ResponseBaseModel();
        //    DateTime _now = DateTime.UtcNow;
        //    int? _errCode = 0;
        //    string _errMsg = string.Empty;
        //    _rp.code = "0";
        //    _rp.msg = string.Empty;

        //    try {
        //        using (POKERDataContext _dc = new POKERDataContext(__cs)) {
        //            _dc.CommandTimeout = 45;
        //            SetProcessPokerInsuranceTranDtlResult _result = new SetProcessPokerInsuranceTranDtlResult();
        //            GetUserInfoByActionCodeRt _actionCodeRt = new GetUserInfoByActionCodeRt();
        //            GetUserInfoByActionCodeRp _actionRp = new GetUserInfoByActionCodeRp();
        //            _actionCodeRt.pActionCode = pRt.ActionCode;
        //            _actionRp = GetUserInfoByActionCode(_actionCodeRt);

        //            List<GetPokerInsuranceTranDtlResult> _setDataLst = new List<GetPokerInsuranceTranDtlResult>();
        //            GetPokerInsuranceTranDtlResult _setData = new GetPokerInsuranceTranDtlResult();
        //            if (_actionRp.UserRID != 0) {
        //                _setData = pRt.CastWithPropertyNames<GetPokerInsuranceTranDtlResult>();
        //                _setData.UpdBy = _actionRp.UserRID;
        //                _setData.CardDetail = "";

        //                _setData.PokaiAppRID = pRt.PokaiAppRID;
        //                if (pRt.RecordState == "U") {
        //                    _setData.RecordState = "U";
        //                } else {
        //                    _setData.RecordState = "I";
        //                    _setData.CrtBy = _actionRp.UserRID;
        //                    _setData.RecStatus = 'A';
        //                    _setData.RecStage = "INSURANCE";
        //                }

        //                if (pRt.IsCompensate == "Y") {
        //                    _setData.RecStage = "COMPENSATE";
        //                    _setData.Amount = _setData.InsuranceAmt * (_setData.InsuranceRate - 1) * -1;
        //                    _setData.RecStatus = 'T';
        //                } else if (pRt.IsCompensate == "N") {
        //                    _setData.Amount = _setData.InsuranceAmt;
        //                    _setData.RecStage = "INSURANCE";
        //                    _setData.RecStatus = 'T';
        //                }
        //                _setDataLst.Add(_setData);

        //                XElement pXMLPokerInsuranceTranDtlList = null;
        //                string _pXMLPokerInsuranceTranDtlStr = Transform.ToXML<GetPokerInsuranceTranDtlResult>(_setDataLst).InnerXml;
        //                pXMLPokerInsuranceTranDtlList = XElement.Parse(_pXMLPokerInsuranceTranDtlStr);

        //                _result = _dc.SetProcessPokerInsuranceTranDtl(0, pRt.PokaiAppRID, pXMLPokerInsuranceTranDtlList, 0, 0, "", ref _errCode, ref _errMsg).ToList().FirstOrDefault();
        //                _rp.code = _errCode.ToString();
        //                _rp.msg = _errMsg;
        //            } else {
        //                _rp.code = "200";
        //                _rp.msg = "User action code fail";
        //            }
        //        }
        //    } catch (Exception _ex) {
        //        _rp.code = "999";
        //        _rp.msg = _ex.Message;
        //    }

        //    Logging("set_poker_ins_tran_dtl", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0);
        //    return _rp;
        //}

        //2.8 set_poker_add_capital_request
        public ResponseBaseModel SetPokerAddCapitalRequest(SetPokerAddCapitalRequestRt pRt) {
            ResponseBaseModel _rp = new ResponseBaseModel();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            _rp.code = "0";
            _rp.msg = string.Empty;

            try {
                using (POKERDataContext _dc = new POKERDataContext(__cs)) {
                    _dc.CommandTimeout = 45;
                    SetProcessPokerAddCapitalRequestResult _result = new SetProcessPokerAddCapitalRequestResult();
                    GetUserInfoByActionCodeRt _actionCodeRt = new GetUserInfoByActionCodeRt();
                    GetUserInfoByActionCodeRp _actionRp = new GetUserInfoByActionCodeRp();
                    _actionCodeRt.pActionCode = pRt.ActionCode;

                    if (pRt.UpdBy != null && pRt.UpdBy != 0) {
                        _actionRp.UserRID = pRt.UpdBy.GetValueOrDefault();
                    } else {
                        _actionRp = GetUserInfoByActionCode(_actionCodeRt);
                    }

                    List<SetPokerAddCapitalRequestRt> _setDataLst = new List<SetPokerAddCapitalRequestRt>();
                    pRt.AgentCommRate = 0;
                    pRt.CompCommRate = 0;
                    string _dencryptIVR = "";

                    if (_actionRp.UserRID != 0 || ((pRt.RecStage == "I" || pRt.RecStage == "A" || pRt.RecStage == "R") && pRt.CapitalAmt == 0)) {
                        if (pRt.Encryped == true && !string.IsNullOrEmpty(pRt.IVRPWD)) {
                            RSACryptoServiceProvider _rsa = new RSACryptoServiceProvider();
                            _rsa.FromXmlString(__privateKeyXML);
                            _dencryptIVR = Encoding.UTF8.GetString(_rsa.Decrypt(Convert.FromBase64String(pRt.IVRPWD), false));
                        } else {
                            _dencryptIVR = pRt.IVRPWD;
                        }

                        Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
                        _symCrpt.Salt = Share.Resources.DbLang.wSalt;

                        if (string.IsNullOrEmpty(_dencryptIVR)) {
                            pRt.IVRPWD = "";
                        } else {
                            pRt.IVRPWD = _symCrpt.Encrypt(_dencryptIVR);
                        }

                        if (_actionRp.UserRID != 0)
                            pRt.UpdBy = _actionRp.UserRID;
                        else
                            pRt.UpdBy = 0;



                        pRt.UUID = "";
                        pRt.RecStage = Convert.ToString(__mapping.ReturnToSunerpOption("RecStage", pRt.RecStage, "PokerTranAgent"));

                        _setDataLst.Add(pRt);
                        XElement pXMLPokerAddCapitalRequestList = null;
                        string _pXMLPokerAddCapitalRequestStr = Transform.ToXML<SetPokerAddCapitalRequestRt>(_setDataLst).InnerXml;
                        pXMLPokerAddCapitalRequestList = XElement.Parse(_pXMLPokerAddCapitalRequestStr);

                        _result = _dc.SetProcessPokerAddCapitalRequest(pXMLPokerAddCapitalRequestList, 0, 0, "", ref _errCode, ref _errMsg).ToList().FirstOrDefault();
                        _rp.code = _errCode.ToString();
                        _rp.msg = _errMsg;

                        /*
                        if (_rp.code == "0" && pRt.RecStage == "ACTIVE") {
                            //XElement pXMLPokerInsTranList = null;
                            XElement pXMLPokerInsRatioList = null;
                            //string _pXMLPokerInsRatioListStr = Transform.ToXML<poker_ins_ratio_list>(pRt.PokerInsRatioList).InnerXml;
                            //pXMLPokerInsRatioList = XElement.Parse(_pXMLPokerInsRatioListStr);

                            XElement pXMLPokerAgentList = null;

                            List<SetProcessPokerSettlementResult> _lst = new List<SetProcessPokerSettlementResult>();
                            _lst = _dc.SetProcessPokerSettlement(0, pRt.PokaiAppRID, 0, pRt.InsBalanceChipAmt, pXMLPokerAgentList, pXMLPokerInsRatioList, 'S', 10, pRt.UpdBy, ref _errCode, ref _errMsg).ToList();
                            _rp.code = _errCode.ToString();
                            _rp.msg = _errMsg;
                        }*/

                    } else {
                        _rp.code = "200";
                        _rp.msg = "User action code fail";
                    }
                }
            } catch (Exception _ex) {
                _rp.code = "999";
                _rp.msg = _ex.Message;
            }

            Logging("set_poker_add_capital_request", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0);
            return _rp;
        }

        public List<GetPokerPlayerSummaryRp> GetPokerPlayerSummary(GetPokerPlayerSummaryRt pRt) {
            List<GetPokerPlayerSummaryRp> _rtn = new List<GetPokerPlayerSummaryRp>();
            DateTime _now = DateTime.UtcNow;
            string _errMsg = string.Empty;
            int _errCode = 0;

            try {
                using (POKERDataContext _dc = new POKERDataContext(__cs)) {
                    _dc.CommandTimeout = 45;

                    List<POKER_GetPlayerSummaryResult> _lst = new List<POKER_GetPlayerSummaryResult>();
                    POKER_GetPlayerSummaryResult _data = new POKER_GetPlayerSummaryResult();
                    _lst = _dc.POKER_GetPlayerSummary(pRt.AgentCodeIn, pRt.FromDT).ToList();

                    //_rp = _lst.CastWithPropertyNames<List<AgentLoginRp>>();
                    _rtn = _lst.Select(s => s.CastWithPropertyNames<GetPokerPlayerSummaryRp>()).ToList();
                }
            } catch (Exception _ex) {
                _errCode = 1;
            }

            Logging("get_poker_player_summary", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rtn), _errCode == 0 ? 200 : 400, 0);
            //InspectError(_errCode, _errMsg);
            return _rtn;
        }

        public GetUserInfoByActionCodeRp GetUserInfoByActionCode(GetUserInfoByActionCodeRt pRt) {
            GetUserInfoByActionCodeRp _rp = new GetUserInfoByActionCodeRp();
            DateTime _now = DateTime.UtcNow;
            _rp.code = "0";
            _rp.msg = string.Empty;
            int? _errCode = 0;
            string _errMsg = "";
            if (pRt == null || string.IsNullOrEmpty(pRt.pActionCode)) {
                _rp.code = "100";
                _rp.msg = "missing action code";
            } else {
                try {
                    using (POKERDataContext _dc = new POKERDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                        _symCrpt.Salt = Lang.wSalt;

                        List<GetUserInfoByActionCodeResult> _lst = new List<GetUserInfoByActionCodeResult>();
                        _lst = _dc.GetUserInfoByActionCode(_symCrpt.Encrypt(pRt.pActionCode), ref _errCode, ref _errMsg).ToList();
                        if (_lst.Any()) {
                            _rp = _lst.FirstOrDefault().CastWithPropertyNames<GetUserInfoByActionCodeRp>();
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = 999;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetUserInfoByActionCode", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0);
            return _rp;
        }


        //3.0  set_process_poker_tran_agent
        public ResponseBaseModel SetProcessPokerTranAgent(SetProcessPokerTranAgentRt pRt) {
            ResponseBaseModel _rp = new ResponseBaseModel();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            if (pRt.TableRID == 0) {
                _rp.code = "998";
                _rp.msg = __errorLst.GetErrorMsgByCode(_rp.code);
            }/* else if (pRt.RecStage == "X" && pRt.EndDT == null) {
                _rp.code = "100";
                _rp.msg = "out_time is required.";
            }*/ else {
                try {
                    using (POKERDataContext _dc = new POKERDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        if (pRt.RecStage != "X") {
                            pRt.RecStage = "O";
                        }
                        string __RecStage = Convert.ToString(__mapping.ReturnToPokerOption("RecStage", pRt.RecStage, "PokerTranAgent"));
                        XElement __pXMLPokerTranAgent = null;
                        XElement __pXMLChipAmt = null;
                        XElement __pXMLTableChipAmt = null;
                        XElement __pXMLContact = null;

                        string __pXMLPokerTranAgentStr = "";
                        string __pXMLChipAmtStr = "";
                        string __pXMLTableChipAmtStr = "";
                        string __pXMLContactStr = "";

                        List<SetProcessPokerTranAgentItem> __PokerTranAgentList = new List<SetProcessPokerTranAgentItem>();
                        SetProcessPokerTranAgentItem __PokerTranAgent = new SetProcessPokerTranAgentItem();
                        List<AmtItem> __ChipAmtList = new List<AmtItem>();
                        List<AmtItem> __TableChipAmtList = new List<AmtItem>();
                        List<ContactItem> __ContactList = new List<ContactItem>();

                        if (pRt != null) {
                            __PokerTranAgent.PokerTranAgentRollRID = pRt.PokerTranAgentRollRID;
                            __PokerTranAgent.PokerAgentRollRID = pRt.PokerAgentRollRID;
                            __PokerTranAgent.AgentCodeIn = pRt.AgentCodeIn;
                            __PokerTranAgent.AuthAgentCodeIn = pRt.AuthAgentCodeIn;
                            __PokerTranAgent.CompNo = pRt.CompNo;
                            __PokerTranAgent.CageCodeIn = pRt.CageCodeIn;
                            __PokerTranAgent.SeatID = pRt.SeatID;
                            __PokerTranAgent.SeatType = pRt.SeatType;
                            __PokerTranAgent.SysRemark = pRt.SysRemark;
                            __PokerTranAgent.SMSRemark = pRt.SMSRemark;
                            __PokerTranAgent.StartDT = pRt.StartDT;

                            __PokerTranAgent.PlayType = pRt.PlayType;
                            __PokerTranAgent.CustType = pRt.CustType;
                            __PokerTranAgent.CustRid = pRt.CustRid;
                            __PokerTranAgent.CustCName = pRt.CustCName;
                            __PokerTranAgent.CustNickName = pRt.CustNickName;
                            __PokerTranAgent.CustIDType = pRt.CustIDType;
                            __PokerTranAgent.CustIDNo = pRt.CustIDNo;
                            __PokerTranAgent.CustRemark = pRt.CustRemark;
                            __PokerTranAgent.SMSStage = pRt.SMSStage;

                            __PokerTranAgent.EndDT = pRt.EndDT;
                            //  __PokerTranAgent.RecStage = pRt.RecStage = Convert.ToString(__mapping.ReturnToSunerpOption("RecStage", pRt.RecStage, "PokerTranAgent"));
                            __PokerTranAgent.RecStage = Convert.ToString(__mapping.ReturnToSunerpOption("RecStage", pRt.RecStage, "PokerTranAgent"));
                            __PokerTranAgent.PokerTranAgentRollStatus = Convert.ToString(__mapping.ReturnToSunerpOption("RecStage", pRt.RecStage, "PokerTranAgent")) == "TERM" ? "T" : "A";
                            __PokerTranAgent.ChipAmt = pRt.ChipAmt;
                            __PokerTranAgent.TableChipAmt = pRt.TableChipAmt;
                            __PokerTranAgent.UpdBy = pRt.UpdBy;
                            __PokerTranAgent.UpdDT = pRt.UpdDT;
                            __PokerTranAgentList.Add(__PokerTranAgent);
                            __pXMLPokerTranAgentStr = Transform.ToXML<SetProcessPokerTranAgentItem>(__PokerTranAgentList).InnerXml;
                            __pXMLPokerTranAgent = XElement.Parse(__pXMLPokerTranAgentStr);
                        }
                        if (pRt.ChipAmtLst != null) {
                            __pXMLChipAmtStr = Transform.ToXML<AmtItemV2>(pRt.ChipAmtLst).InnerXml;
                            __pXMLChipAmt = XElement.Parse(__pXMLChipAmtStr);
                        }

                        if (pRt.TableChipAmtLst != null) {
                            __pXMLTableChipAmtStr = Transform.ToXML<AmtItemV2>(pRt.TableChipAmtLst).InnerXml;
                            __pXMLTableChipAmt = XElement.Parse(__pXMLTableChipAmtStr);
                        }

                        if (pRt.ContactLst != null) {
                            pRt.ContactLst.ForEach(q => q.CustRID = __PokerTranAgent.CustRid);
                            pRt.ContactLst.ForEach(q => q.VoidBy = __PokerTranAgent.UpdBy);
                            pRt.ContactLst.ForEach(q => q.VoidDT = __PokerTranAgent.UpdDT);

                            __pXMLContactStr = Transform.ToXML<ContactItem>(pRt.ContactLst).InnerXml;
                            __pXMLContact = XElement.Parse(__pXMLContactStr);
                        }

                        List<SetProcessPokerTranAgentResult> _lst = new List<SetProcessPokerTranAgentResult>();
                        _lst = _dc.SetProcessPokerTranAgent(pRt.PokerTranRID, pRt.PokaiAppRID, pRt.TableRID, pRt.NewTableRID, __RecStage, __pXMLPokerTranAgent, __pXMLChipAmt, __pXMLTableChipAmt, __pXMLContact, 0, 0, ref _errCode, ref _errMsg).ToList();
                        _rp.code = _errCode.ToString();
                        _rp.msg = _errMsg;
                    }
                } catch (Exception _ex) {
                    _rp.code = "999";
                    _rp.msg = _ex.Message;
                }
            }
            Logging("set_process_poker_tran_agent", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0);
            return _rp;
        }

        //3.1  set_process_poker_player_queue
        //public ResponseBaseModel SetProcessPokerPlayerQueue(SetProcessPokerPlayerQueueRt pRt) {
        //    ResponseBaseModel _rp = new ResponseBaseModel();
        //    DateTime _now = DateTime.UtcNow;
        //    int? _errCode = 0;
        //    string _errMsg = string.Empty;

        //    try {
        //        using (POKERDataContext _dc = new POKERDataContext(__cs)) {
        //            _dc.CommandTimeout = 45;
        //            PokerTranAgentRollLstItem __pokerTranAgentRollRt = pRt.PokerTranAgentRollLst.FirstOrDefault();
        //            PokerAgentRollLstItem __pokerAgentRollRt = pRt.PokerAgentRollLst.FirstOrDefault();

        //            if (__pokerAgentRollRt.RecStage != "X") {
        //                __pokerAgentRollRt.RecStage = "O";
        //            }
        //            XElement __pXMLPokerTranAgentRoll = null;
        //            XElement __pXMLPokerAgentRoll = null;
        //            XElement __pXMLChipAmt = null;
        //            XElement __pXMLTableChipAmt = null;

        //            string __pXMLPokerTranAgentRollStr = "";
        //            string __pXMLPokerAgentRollStr = "";
        //            string __pXMLChipAmtStr = "";
        //            string __pXMLTableChipAmtStr = "";

        //            List<PokerTranAgentRollLstItem> __PokerTranAgentRollList = new List<PokerTranAgentRollLstItem>();
        //            PokerTranAgentRollLstItem __PokerTranAgentRoll = new PokerTranAgentRollLstItem();
        //            List<PokerAgentRollLstItemV2> __PokerAgentRollList = new List<PokerAgentRollLstItemV2>();
        //            PokerAgentRollLstItemV2 __PokerAgentRoll = new PokerAgentRollLstItemV2();

        //            List<AmtItemV2> __ChipAmtList = new List<AmtItemV2>();
        //            List<AmtItemV2> __TableChipAmtList = new List<AmtItemV2>();

        //            if (__pokerAgentRollRt != null) {
        //                __PokerAgentRoll.PokerAgentRollRID = __pokerAgentRollRt.PokerAgentRollRID;
        //                __PokerAgentRoll.AgentCodeIn = __pokerAgentRollRt.AgentCodeIn;
        //                __PokerAgentRoll.AuthAgentCodeIn = __pokerAgentRollRt.AuthAgentCodeIn;
        //                __PokerAgentRoll.CurrCode = __pokerAgentRollRt.CurrCode;
        //                __PokerAgentRoll.ChipCode = __pokerAgentRollRt.ChipCode;
        //                __PokerAgentRoll.FxRate = __pokerAgentRollRt.FxRate;
        //                __PokerAgentRoll.SysRemark = __pokerAgentRollRt.SysRemark;
        //                __PokerAgentRoll.SMSRemark = __pokerAgentRollRt.SMSRemark;
        //                __PokerAgentRoll.StartDT = __pokerAgentRollRt.StartDT;
        //                __PokerAgentRoll.EndDT = __pokerAgentRollRt.EndDT;
        //                __PokerAgentRoll.RecStage = Convert.ToString(__mapping.ReturnToSunerpOption("RecStage", __pokerAgentRollRt.RecStage, "PokerTranAgent"));
        //                __PokerAgentRoll.CapitalAmt = __pokerAgentRollRt.CapitalAmt;
        //                __PokerAgentRoll.ChipAmt = __pokerAgentRollRt.ChipAmt;
        //                __PokerAgentRoll.TableChipAmt = __pokerAgentRollRt.TableChipAmt;
        //                __PokerAgentRoll.UpdBy = __pokerAgentRollRt.UpdBy;
        //                __PokerAgentRoll.UpdDT = __pokerAgentRollRt.UpdDT;
        //                __PokerAgentRoll.CompCommRate = __pokerAgentRollRt.CompCommRate;
        //                __PokerAgentRoll.AgentCommRate = __pokerAgentRollRt.AgentCommRate;
        //                __PokerAgentRoll.IsOwner = __pokerAgentRollRt.IsOwner;
        //                __PokerAgentRoll.CrtTimestamp = __pokerAgentRollRt.UpdDT;
        //                __PokerAgentRoll.CrtBy = __pokerAgentRollRt.CrtBy;
        //                __PokerAgentRollList.Add(__PokerAgentRoll);
        //                __pXMLPokerAgentRollStr = Transform.ToXML<PokerAgentRollLstItemV2>(__PokerAgentRollList).InnerXml;
        //                __pXMLPokerAgentRoll = XElement.Parse(__pXMLPokerAgentRollStr);
        //            }

        //            if (__pokerAgentRollRt.ChipAmtLst != null) {
        //                __pXMLChipAmtStr = Transform.ToXML<AmtItemV2>(__pokerAgentRollRt.ChipAmtLst).InnerXml;
        //                __pXMLChipAmt = XElement.Parse(__pXMLChipAmtStr);
        //            }

        //            if (__pokerAgentRollRt.TableChipAmt != null) {
        //                __pXMLTableChipAmtStr = Transform.ToXML<AmtItemV2>(__pokerAgentRollRt.TableChipAmtLst).InnerXml;
        //                __pXMLTableChipAmt = XElement.Parse(__pXMLTableChipAmtStr);
        //            }


        //            if (__pokerTranAgentRollRt != null) {
        //                __PokerTranAgentRoll.PokerTranAgentRollRID = __pokerTranAgentRollRt.PokerTranAgentRollRID;
        //                __PokerTranAgentRoll.PokerAgentRollRID = __pokerTranAgentRollRt.PokerAgentRollRID;
        //                __PokerTranAgentRoll.PokerTranRID = __pokerTranAgentRollRt.PokerTranRID;
        //                __PokerTranAgentRoll.AgentCodeIn = __pokerTranAgentRollRt.AgentCodeIn;
        //                __PokerTranAgentRoll.SeatID = __pokerTranAgentRollRt.SeatID;
        //                __PokerTranAgentRoll.SeatType = __pokerTranAgentRollRt.SeatType;
        //                __PokerTranAgentRoll.RecStatus = __pokerTranAgentRollRt.RecStatus;
        //                __PokerTranAgentRoll.StartDT = __pokerTranAgentRollRt.StartDT;
        //                __PokerTranAgentRoll.EndDT = __pokerTranAgentRollRt.EndDT;
        //                __PokerTranAgentRoll.UpdBy = __pokerTranAgentRollRt.UpdBy;
        //                __PokerTranAgentRoll.UpdDT = __pokerTranAgentRollRt.UpdDT;
        //                __PokerTranAgentRollList.Add(__PokerTranAgentRoll);
        //                __pXMLPokerTranAgentRollStr = Transform.ToXML<PokerTranAgentRollLstItem>(__PokerTranAgentRollList).InnerXml;
        //                __pXMLPokerTranAgentRoll = XElement.Parse(__pXMLPokerTranAgentRollStr);
        //            }
        //            List<SetProcessPokerPlayerQueueResult> _lst = new List<SetProcessPokerPlayerQueueResult>();
        //            _lst = _dc.SetProcessPokerPlayerQueue(__pXMLPokerTranAgentRoll, __pXMLPokerAgentRoll, __pXMLChipAmt, __pXMLTableChipAmt, 0, 0, ref _errCode, ref _errMsg).ToList();
        //            _rp.code = _errCode.ToString();
        //            _rp.msg = _errMsg;
        //        }
        //    } catch (Exception _ex) {
        //        _rp.code = "999";
        //        _rp.msg = _ex.Message;
        //    }

        //    Logging("set_process_poker_player_queue", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0);
        //    return _rp;
        //}

        //3.2  get_poker_reserve_lst
        public GetPokerReserveLstRp GetPokerReserveLst(GetPokerReserveLstRt pRt) {

            GetPokerReserveLstRp _rtn = new GetPokerReserveLstRp();
            List<PokerReserveItem> _pokerReserveLst = new List<PokerReserveItem>();
            DateTime _now = DateTime.UtcNow;
            string _errMsg = string.Empty;
            int? _errCode = 0;

            try {
                using (POKERDataContext _dc = new POKERDataContext(__cs)) {
                    _dc.CommandTimeout = 45;

                    List<GetPokerReserveLstResult> _lst = new List<GetPokerReserveLstResult>();
                    GetPokerReserveLstResult _data = new GetPokerReserveLstResult();
                    _lst = _dc.GetPokerReserveLst(pRt.PokaiAppRID, 0, pRt.AgentcodeIn, pRt.CompNo, pRt.CageCodeIn, pRt.GameType, pRt.PokerDate, "", "").ToList();
                    foreach (GetPokerReserveLstResult item in _lst) {
                        _pokerReserveLst.Add(new PokerReserveItem {
                            PokerReserveRID = item.PokerReserveRID,
                            GameType = item.GameType,
                            PokerAgentRollRID = item.PokerAgentRollRID,
                            AgentCodeIn = item.AgentCodeIn,
                            CompNo = item.CompNo,
                            CageCodeIn = item.CageCodeIn,
                            PokerTranRID = item.PokerTranRID,
                            PokerDate = item.PokerDate,
                            ReservedDT = item.ReservedDT,
                            ReservedCount = item.ReservedCount,
                            RecStage = item.RecStage,
                            CrtTimestamp = item.CrtTimestamp,
                            UpdByCName = item.UpdByCName,
                            UptDT = item.UpdDT,
                            CustNickName = item.CustNickName,
                            CustPhoto = item.CustPhoto
                        });
                    }
                    _rtn.wLst = _pokerReserveLst.Count() > 0 ? _pokerReserveLst : null;
                    _rtn.code = "0";
                    _rtn.msg = "";
                }
            } catch (Exception _ex) {
                _errCode = 999;
                _errMsg = _ex.Message;
            }

            Logging("get_poker_reserve_lst", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rtn), _errCode == 0 ? 200 : 400, 0);
            return _rtn;
        }

        //3.3 set_poker_reserve
        public ResponseBaseModel SetPokerReserve(SetPokerReserveLstRt pRt) {
            ResponseBaseModel _rp = new ResponseBaseModel();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (POKERDataContext _dc = new POKERDataContext(__cs)) {
                    _dc.CommandTimeout = 45;
                    XElement pXMLPokerReserve = null;
                    SetPokerReserveRt __pokerReserve = new SetPokerReserveRt();
                    List<SetPokerReserveRt> __pokerReserveList = new List<SetPokerReserveRt>();
                    __pokerReserveList = pRt.PokeReserveLst;
                    if (pRt != null) {
                        //__pokerReserve.PokerReserveRID = pRt.PokerReserveRID == null ? 0 : pRt.PokerReserveRID;
                        //__pokerReserve.GameType = pRt.GameType;
                        //__pokerReserve.PokerAgentRollRID = pRt.PokerAgentRollRID == null ? 0 : pRt.PokerAgentRollRID;
                        //__pokerReserve.AgentCodeIn = pRt.AgentCodeIn;
                        //__pokerReserve.CompNo = pRt.CompNo;
                        //__pokerReserve.CageCodeIn = pRt.CageCodeIn;
                        //__pokerReserve.PokaiAppRID = pRt.PokaiAppRID;
                        //__pokerReserve.PokerDate = pRt.PokerDate;
                        //__pokerReserve.ReservedDT = pRt.ReservedDT;
                        //__pokerReserve.ReservedCount = pRt.ReservedCount;
                        //__pokerReserve.RecStage = pRt.RecStage;
                        //__pokerReserve.CrtTimestamp = pRt.CrtTimestamp;
                        //__pokerReserve.CrtBy = pRt.CrtBy;
                        //__pokerReserve.UpdBy = pRt.UpdBy;
                        //__pokerReserve.UptDT = pRt.UptDT;
                        //__pokerReserve.RecordState = pRt.RecordState;
                        //__pokerReserveList.Add(__pokerReserve);
                        string _pXMLPokerReserveStr = Transform.ToXML<SetPokerReserveRt>(pRt.PokeReserveLst).InnerXml;
                        pXMLPokerReserve = XElement.Parse(_pXMLPokerReserveStr);
                    }
                    List<SetPokerReserveResult> _lst = new List<SetPokerReserveResult>();
                    _lst = _dc.SetPokerReserve(pXMLPokerReserve, 0, 0, null, ref _errCode, ref _errMsg).ToList();
                    _rp.code = _errCode.ToString();
                    _rp.msg = _errMsg;
                }
            } catch (Exception _ex) {
                _rp.code = "999";
                _rp.msg = _ex.Message;
            }

            Logging("set_poker_reserve", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0);
            return _rp;
        }

        //3.5 get_poker_table_seat_list
        public List<GetPokerTableSeatLstRp> GetPokerTableSeatLst(GetPokerTableSeatLstRt pRt) {
            List<GetPokerTableSeatLstRp> _rtn = new List<GetPokerTableSeatLstRp>();
            DateTime _now = DateTime.UtcNow;
            string _errMsg = string.Empty;
            int _errCode = 0;

            try {
                using (POKERDataContext _dc = new POKERDataContext(__cs)) {
                    _dc.CommandTimeout = 45;

                    List<GetPokerTableSeatLstResult> _lst = new List<GetPokerTableSeatLstResult>();
                    GetPokerTableSeatLstResult _data = new GetPokerTableSeatLstResult();
                    _lst = _dc.GetPokerTableSeatLst(pRt.PokerTranRID, pRt.PokaiAppRID, pRt.TableRID).ToList();

                    //_rp = _lst.CastWithPropertyNames<List<AgentLoginRp>>();
                    _rtn = _lst.Select(s => s.CastWithPropertyNames<GetPokerTableSeatLstRp>()).ToList();
                }
            } catch (Exception _ex) {
                _errCode = 1;
            }

            Logging("get_poker_table_seat_list", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rtn), _errCode == 0 ? 200 : 400, 0);
            //InspectError(_errCode, _errMsg);
            return _rtn;
        }

        //3.6 get_poker_agent_add_capital_dtl

        public List<GetPokerAgentAddCapitalDtlRp> GetPokerAgentAddCapitalDtl(GetPokerAgentAddCapitalDtlRt pRt) {
            List<GetPokerAgentAddCapitalDtlRp> _rtn = new List<GetPokerAgentAddCapitalDtlRp>();
            DateTime _now = DateTime.UtcNow;
            string _errMsg = string.Empty;
            int _errCode = 0;

            try {
                using (POKERDataContext _dc = new POKERDataContext(__cs)) {
                    _dc.CommandTimeout = 45;

                    List<GetPokerAgentRollDtl_ByRowIDResult> _lst = new List<GetPokerAgentRollDtl_ByRowIDResult>();
                    GetPokerAgentRollDtl_ByRowIDResult _data = new GetPokerAgentRollDtl_ByRowIDResult();
                    _lst = _dc.GetPokerAgentRollDtl_ByRowID(pRt.PokerAgentRollRID).ToList();
                    List<GetPokerAgentAddCapitalDtlRp> _rtnLst = new List<GetPokerAgentAddCapitalDtlRp>();

                    foreach (GetPokerAgentRollDtl_ByRowIDResult item in _lst) {
                        _rtnLst.Add(
                            new GetPokerAgentAddCapitalDtlRp() {
                                PokerAgentRollRID = pRt.PokerAgentRollRID ?? 0,
                                PokerCentreRID = item.PokerCentreRID,
                                Amount = item.Amount ?? 0,
                                ChipAmt = item.ChipAmt ?? 0,
                                CommAmt = item.CommAmt ?? 0,
                                RollDT = item.RollDT,
                                CurrCode = item.CurrCode,
                                CashAmt = item.CashAmtCommRate + item.ChipBAmtCommRate,
                                IOUAmt = item.IOUAmtCommRate
                            });

                    }

                    //_rp = _lst.CastWithPropertyNames<List<AgentLoginRp>>();
                    _rtn = _rtnLst.Select(s => s.CastWithPropertyNames<GetPokerAgentAddCapitalDtlRp>()).ToList();
                }
            } catch (Exception _ex) {
                _errCode = 1;
            }

            Logging("get_poker_table_seat_list", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rtn), _errCode == 0 ? 200 : 400, 0);
            //InspectError(_errCode, _errMsg);
            return _rtn;
        }

        //3.7 set_poker_rolling_card
        public SetPokerRollingCardRp SetPokerRollingCard(SetPokerRollingCardRt pRt) {
            SetPokerRollingCardRp _rp = new SetPokerRollingCardRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (POKERDataContext _dc = new POKERDataContext(__cs)) {
                    _dc.CommandTimeout = 45;
                    List<SetPokerRollingCardResult> _lst = new List<SetPokerRollingCardResult>();
                    _lst = _dc.SetPokerRollingCard(pRt.AgentCodeIn, pRt.MainCompNo, pRt.CageCodeIn, pRt.CompNo, pRt.UpdBy, ref _errCode, ref _errMsg).ToList();

                    _rp.RollTranNo = _lst.Select(s => s.RollTranNo).FirstOrDefault();
                    _rp.code = _errCode.ToString();
                    _rp.msg = _errMsg;
                }
            } catch (Exception _ex) {
                _rp.code = "999";
                _rp.msg = _ex.Message;
            }


            Logging("set_poker_rolling_card", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0);
            return _rp;
        }

        //4.1
        public GetForgotPasswordRp GetForgotPassword(GetForgotPasswordRt pRt) {
            GetForgotPasswordRp _rp = new GetForgotPasswordRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (POKERDataContext _dc = new POKERDataContext(__cs)) {
                    _dc.CommandTimeout = 45;
                    List<GetPokerAgent_ForgotPwdResult> _lst = new List<GetPokerAgent_ForgotPwdResult>();
                    GetPokerAgent_ForgotPwdResult _rtn = new GetPokerAgent_ForgotPwdResult();
                    _lst = _dc.GetPokerAgent_ForgotPwd(pRt.AreaCode, pRt.PhoneNo).ToList();
                    if (_lst.Count > 0) {
                        _rtn = _lst.FirstOrDefault();
                        _rp.ID = _rtn.RowID;
                        _rp.Status = "N";
                        List<GetForgotPasswordUserRp> _userLst = new List<GetForgotPasswordUserRp>();
                        GetForgotPasswordUserRp _user = new GetForgotPasswordUserRp() {
                            ID = _rtn.RowID,
                            AgentType = "",
                            AgentCode = "",
                            AgentCName = _rtn.PokerNickName,
                            AgentEName = _rtn.PokerNickName,
                            AccountTypeName = "",
                            AgentTiers = "",
                            Active = true,
                            IsResetPassword = false,
                            DynamicPassword = false,
                            AgentId = _rtn.RowID,
                            AgentCodeIn = _rtn.RowID.ToString(),
                            AuthId = null,
                            AuthAgentCodeIn = null
                        };
                        _userLst.Add(_user);
                        _rp.Users = _userLst;
                    } else {
                        _rp.Message = "該電話號碼沒有登記";
                        _rp.StatusCode = 422;
                    }
                }
            } catch (Exception _ex) {
                _rp.code = "999";
                _rp.msg = _ex.Message;
            }


            Logging("get_forgot_password", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0);
            return _rp;
        }


        //4.2
        public SetSendTPWDRp SetSendTPWD(SetSendTPWDRt pRt) {
            SetSendTPWDRp _rp = new SetSendTPWDRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (POKERDataContext _dc = new POKERDataContext(__cs)) {
                    _dc.CommandTimeout = 45;
                    //List<SetPokerRollingCardResult> _lst = new List<SetPokerRollingCardResult>();
                    //_lst = _dc.SetPokerRollingCard(pRt.AgentCodeIn, pRt.MainCompNo, pRt.CageCodeIn, pRt.CompNo, pRt.UpdBy, ref _errCode, ref _errMsg).ToList();

                    //_rp.RollTranNo = _lst.Select(s => s.RollTranNo).FirstOrDefault();
                    //_rp.code = _errCode.ToString();
                    //_rp.msg = _errMsg;
                    //string _tel = pRt.AreaCode + "-" + pRt.PhoneNo;
                    List<SetProcessPokerOTPResult> _lst = new List<SetProcessPokerOTPResult>();
                    var chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789";
                    var stringChars = new char[5];
                    var random = new Random();

                    for (int i = 0; i < stringChars.Length; i++) {
                        stringChars[i] = chars[random.Next(chars.Length)];
                    }

                    var finalString = new String(stringChars);
                    _lst = _dc.SetProcessPokerOTP(pRt.AgentId, pRt.AreaCode.ToString(), pRt.PhoneNo.ToString(), "SET", 0, finalString, ref _errCode, ref _errMsg).ToList();
                    if (_lst.Count > 0) {

                        _rp.CaptchaCode = Convert.ToBase64String(GenerateImage2(finalString));
                        _rp.CaptchaToken = "";
                        _rp.VerificationCode = finalString;
                        _rp.TPWD = _lst.FirstOrDefault().OneTimePassword ?? 0;
                        string _smsResultMsg = "";
                        SMSInfo _smsInfo = new SMSInfo();
                        if ((_lst.FirstOrDefault().OneTimePassword ?? 0) != 0) {
                            Data.RequestModels.SMS.SetTransferSMSRt _smsRt = new Data.RequestModels.SMS.SetTransferSMSRt() {
                                pTelNo = "+" + pRt.AreaCode + "-" + pRt.PhoneNo,
                                pAgentCodeIn = pRt.AgentId.ToString(),
                                pResult = (_lst.FirstOrDefault().OneTimePassword ?? 0).ToString(),
                                pSMSType = SMSTemplateType.SMS_ONETIME_PW,
                                pRowID = _lst.FirstOrDefault().RequestID,
                                pCompNo = 95
                            };
                            //_smsInfo.SetTransferSMS(_smsRt, ref _smsResultMsg);
                            _smsResultMsg = _smsInfo.SetOneTimePassword(pRt.AreaCode.ToString(), pRt.PhoneNo.ToString(), pRt.AgentId.ToString(), (_lst.FirstOrDefault().OneTimePassword ?? 0).ToString(), _lst.FirstOrDefault().RequestID);
                        }
                    } else if (_errCode == 1001) {
                        _rp.Message = "三小時內已超過驗證上限";
                        _rp.StatusCode = 422;
                    }
                }
            } catch (Exception _ex) {
                _rp.code = "999";
                _rp.msg = _ex.Message;
            }


            Logging("set_send_TPWD", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0);
            return _rp;
        }


        //4.3
        public SetSendTPWDRp SetVerificationCode(SetSendTPWDRt pRt) {
            SetSendTPWDRp _rp = new SetSendTPWDRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (POKERDataContext _dc = new POKERDataContext(__cs)) {
                    _dc.CommandTimeout = 45;
                    //    List<SetPokerRollingCardResult> _lst = new List<SetPokerRollingCardResult>();
                    //    _lst = _dc.SetPokerRollingCard(pRt.AgentCodeIn, pRt.MainCompNo, pRt.CageCodeIn, pRt.CompNo, pRt.UpdBy, ref _errCode, ref _errMsg).ToList();

                    //    _rp.RollTranNo = _lst.Select(s => s.RollTranNo).FirstOrDefault();
                    //    _rp.code = _errCode.ToString();
                    //    _rp.msg = _errMsg;
                    //}
                    var chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789";
                    var stringChars = new char[5];
                    var random = new Random();

                    for (int i = 0; i < stringChars.Length; i++) {
                        stringChars[i] = chars[random.Next(chars.Length)];
                    }

                    var finalString = new String(stringChars);

                    _dc.SetProcessPokerOTP(pRt.AgentId, pRt.AreaCode.ToString(), pRt.PhoneNo.ToString(), "UPDATE", 0, finalString, ref _errCode, ref _errMsg).ToList();

                    // string base64String = Convert.ToBase64String(GenerateImage2(finalString));

                    _rp.CaptchaCode = Convert.ToBase64String(GenerateImage2(finalString));
                    _rp.CaptchaToken = "";
                    _rp.VerificationCode = finalString;
                    _rp.TPWD = 0;
                }
            } catch (Exception _ex) {
                _rp.code = "999";
                _rp.msg = _ex.Message;
            }


            Logging("set_verification_code", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0);
            return _rp;
        }


        //4.4
        public ResetPasswordRp ValidateTPWD(ValidateTPWDRt pRt) {
            ResetPasswordRp _rp = new ResetPasswordRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (POKERDataContext _dc = new POKERDataContext(__cs)) {
                    _dc.CommandTimeout = 45;
                    //string _tel = pRt.AreaCode + "-" + pRt.PhoneNo;
                    List<SetProcessPokerOTPResult> _lst = new List<SetProcessPokerOTPResult>();
                    _lst = _dc.SetProcessPokerOTP(pRt.AgentId, pRt.AreaCode.ToString(), pRt.PhoneNo.ToString(), "CHECK", pRt.TPWD, pRt.VerificationCode, ref _errCode, ref _errMsg).ToList();
                    if (_lst.Count() > 0) {
                        _rp.Message = "Success";
                        _rp.StatusCode = 200;
                    } else {
                        _rp.Message = "Failed";
                        _rp.StatusCode = 201;

                    }
                    //List<SetPokerRollingCardResult> _lst = new List<SetPokerRollingCardResult>();
                    //_lst = _dc.SetPokerRollingCard(pRt.AgentCodeIn, pRt.MainCompNo, pRt.CageCodeIn, pRt.CompNo, pRt.UpdBy, ref _errCode, ref _errMsg).ToList();

                    //_rp.RollTranNo = _lst.Select(s => s.RollTranNo).FirstOrDefault();
                    //_rp.code = _errCode.ToString();
                    //_rp.msg = _errMsg;
                }
            } catch (Exception _ex) {
                _rp.code = "999";
                _rp.msg = _ex.Message;
            }


            Logging("validate_TPW", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0);
            return _rp;
        }


        //4.5
        public ResetPasswordRp SetLoginPassword(SetLoginPasswordRt pRt) {
            ResetPasswordRp _rp = new ResetPasswordRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (POKERDataContext _dc = new POKERDataContext(__cs)) {
                    _dc.CommandTimeout = 45;
                    List<SetProcessPokerAgent_PWDResult> _lst = new List<SetProcessPokerAgent_PWDResult>();
                    if (pRt.NewPassword != "" && pRt.NewPasswordConfirmation != "" && pRt.NewPassword != pRt.NewPasswordConfirmation) {
                        _rp.StatusCode = 425;
                        _rp.Message = __errorLst.GetErrorMsgByCode(Convert.ToString(_rp.StatusCode));
                    } else {
                        _lst = _dc.SetProcessPokerAgent_PWD(pRt.AgentId, pRt.NewPassword, ref _errCode, ref _errMsg).ToList();

                        _rp.code = _errCode.ToString();
                        _rp.msg = _errMsg;
                        _rp.Message = "Success";
                        _rp.StatusCode = 200;
                    }
                }
            } catch (Exception _ex) {
                _rp.code = "999";
                _rp.msg = _ex.Message;
            }


            Logging("set_login_password", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0);
            return _rp;
        }


        //4.6 updatePassword
        public ResetPasswordRp SetNewLoginPassword(SetNewLoginPasswordRt pRt) {
            ResetPasswordRp _rp = new ResetPasswordRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            if (string.IsNullOrEmpty(pRt.AreaCode) || string.IsNullOrEmpty(pRt.PhoneNo) || pRt.AgentId == 0) {
                _rp.StatusCode = 427;
                _rp.Message = __errorLst.GetErrorMsgByCode(Convert.ToString(_rp.StatusCode));
            } else {
                try {
                    using (POKERDataContext _dc = new POKERDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        List<GetPokerAgentPWByRowIDResult> _pokerAgentLst = new List<GetPokerAgentPWByRowIDResult>();
                        _pokerAgentLst = _dc.GetPokerAgentPWByRowID(pRt.AgentId).ToList();
                        if (_pokerAgentLst.FirstOrDefault().Password != pRt.OldPassword) {
                            _rp.StatusCode = 423;
                            _rp.Message = __errorLst.GetErrorMsgByCode(Convert.ToString(_rp.StatusCode));
                        } else if (pRt.NewPassword != "" && pRt.NewPasswordConfirmation != "" && pRt.NewPassword != pRt.NewPasswordConfirmation) {
                            _rp.StatusCode = 425;
                            _rp.Message = __errorLst.GetErrorMsgByCode(Convert.ToString(_rp.StatusCode));
                        } else if (pRt.NewPassword == pRt.OldPassword) {
                            _rp.StatusCode = 426;
                            _rp.Message = __errorLst.GetErrorMsgByCode(Convert.ToString(_rp.StatusCode));
                        } else if (_pokerAgentLst != null) {

                            List<SetProcessPokerAgent_PWDResult> _setAgentLst = new List<SetProcessPokerAgent_PWDResult>();
                            _setAgentLst = _dc.SetProcessPokerAgent_PWD(pRt.AgentId, pRt.NewPassword, ref _errCode, ref _errMsg).ToList();
                            _rp.code = _errCode.ToString();
                            _rp.msg = _errMsg;
                            _rp.Message = "Success";
                            _rp.StatusCode = 200;
                        } else {
                            _rp.StatusCode = 424;
                            _rp.Message = __errorLst.GetErrorMsgByCode(Convert.ToString(_rp.StatusCode));
                        }
                    }

                } catch (Exception _ex) {
                    _rp.code = "999";
                    _rp.msg = _ex.Message;
                }
            }
            Logging("updatePassword", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0);
            return _rp;
        }

        //5.1
        public ResetPasswordRp EncryptPW() {
            ResetPasswordRp _rp = new ResetPasswordRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (POKERDataContext _dc = new POKERDataContext(__cs)) {
                    _dc.CommandTimeout = 45;
                    List<GetPokerAgentPWByRowIDResult> _pokerAgentLst = new List<GetPokerAgentPWByRowIDResult>();
                    _pokerAgentLst = _dc.GetPokerAgentPWByRowID(0).ToList();

                    if (_pokerAgentLst != null) {
                        foreach (GetPokerAgentPWByRowIDResult _agentPWDate in _pokerAgentLst) {
                            //ToMD5(_agentPWDate.Password);
                            _dc.SetProcessPokerAgent_PWD(_agentPWDate.RowID, ToMD5(ToMD5(_agentPWDate.Password) + "suncitygrouppasswordsalt"), ref _errCode, ref _errMsg).ToList();
                        }
                    }
                }

            } catch (Exception _ex) {
                _rp.code = "999";
                _rp.msg = _ex.Message;
            }
            return _rp;
        }

        //5.2
        public CheckAppChangeRp CheckAppChange() {
            CheckAppChangeRp _rp = new CheckAppChangeRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (POKERDataContext _dc = new POKERDataContext(__cs)) {
                    _dc.CommandTimeout = 45;
                    List<GetSysTableValue_ByItemCodeResult> _lst = new List<GetSysTableValue_ByItemCodeResult>();
                    GetSysTableValue_ByItemCodeResult _rtn = new GetSysTableValue_ByItemCodeResult();
                    _lst = _dc.GetSysTableValue_ByItemCode("Is_Enable_APP_Change").ToList();
                    _rp.IsEnable = _lst.Select(s => s.ItemValue).FirstOrDefault() ?? "";

                    _lst = _dc.GetSysTableValue_ByItemCode("Check_Ver_APP_Change_APK").ToList();
                    _rp.CheckVersion_Android = _lst.Select(s => s.ItemValue).FirstOrDefault() ?? "";

                    _lst = _dc.GetSysTableValue_ByItemCode("Check_Ver_APP_Change_IPA").ToList();
                    _rp.CheckVersion_IOS = _lst.Select(s => s.ItemValue).FirstOrDefault() ?? "";

                }
                //    _rp.CheckVersion_Android = "2.3.5";
                //_rp.CheckVersion_IOS = "2.3.5";
                //_rp.IsEnable = "Y";
            } catch (Exception _ex) {
                _rp.code = "999";
                _rp.msg = _ex.Message;
            }


            Logging("checkAppChange", _now, "", JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0);
            return _rp;
        }

        public string ToMD5(string str) {
            using (var cryptoMD5 = System.Security.Cryptography.MD5.Create()) {
                //將字串編碼成 UTF8 位元組陣列
                var bytes = Encoding.UTF8.GetBytes(str);

                //取得雜湊值位元組陣列
                var hash = cryptoMD5.ComputeHash(bytes);

                //取得 MD5
                var md5 = BitConverter.ToString(hash)
                  .Replace("-", String.Empty)
                  .ToLower();

                return md5;
            }
        }

        private void Logging(string pApiName, DateTime pRequestTimeUTC, string pRequestBody, string pResponseBody, decimal pResponseStatus, long pUserRid) {
            if (ConfigurationManager.AppSettings["ElasticSearchEndPoint"] != null) {
                string _elasticEndpoint = ConfigurationManager.AppSettings["ElasticSearchEndPoint"].ToString();
                string _indexName = "rollsmary-webapi-poker-" + Utils.Now.ToString("yyyyMMdd");
                Share.WebAPI.Models.APICallLoggingModel _log = new Share.WebAPI.Models.APICallLoggingModel() {
                    RequestTimeUTC = pRequestTimeUTC,
                    ClientIP = HttpContext.Current != null ? HttpContext.Current.Request.UserHostAddress : "",
                    App = "POKER",
                    Direction = Share.WebAPI.Models.LoggingDirection.IN,
                    ApiName = pApiName,
                    ClientRequestTime = new DateTime(1990, 1, 1),
                    ResponseTimeUTC = DateTime.UtcNow,
                    RequestBody = pRequestBody,
                    ResponseStatus = pResponseStatus,
                    ResponseBody = pResponseBody,
                    UserRID = pUserRid
                };

                Share.WebAPI.Helper.Utils.ElasticLoggingApiCall(_elasticEndpoint, _indexName, _log);
            }
        }

        private void Logging(string pApiName, DateTime pRequestTimeUTC, string pRequestHeader, string pRequestBody, string pResponseBody, decimal pResponseStatus, long pUserRid) {
            if (ConfigurationManager.AppSettings["ElasticSearchEndPoint"] != null) {
                string _elasticEndpoint = ConfigurationManager.AppSettings["ElasticSearchEndPoint"].ToString();
                string _indexName = "rollsmary-webapi-poker-" + Utils.Now.ToString("yyyyMMdd");
                Share.WebAPI.Models.APICallLoggingModel _log = new Share.WebAPI.Models.APICallLoggingModel() {
                    RequestTimeUTC = pRequestTimeUTC,
                    ClientIP = HttpContext.Current != null ? HttpContext.Current.Request.UserHostAddress : "",
                    App = "POKER",
                    Direction = Share.WebAPI.Models.LoggingDirection.IN,
                    ApiName = pApiName,
                    ClientRequestTime = new DateTime(1990, 1, 1),
                    ResponseTimeUTC = DateTime.UtcNow,
                    RequestHeader = pRequestHeader,
                    RequestBody = pRequestBody,
                    ResponseStatus = pResponseStatus,
                    ResponseBody = pResponseBody,
                    UserRID = pUserRid

                };

                Share.WebAPI.Helper.Utils.ElasticLoggingApiCall(_elasticEndpoint, _indexName, _log);
            }
        }

        //4.7 mobile
        public GetPokerPlayerByTelRp GetPokerPlayerByTel(GetPokerPlayerByTelRt pRt, HttpRequestMessage request) {
            GetPokerPlayerByTelRp _rp = new GetPokerPlayerByTelRp();
            string _requestHeader = "";
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            var _accept = request.Headers.GetValues("Accept").FirstOrDefault();
            var _model = request.Headers.GetValues("X-Client-Model").FirstOrDefault();
            var _version = request.Headers.GetValues("X-Client-Version").FirstOrDefault();
            var _type = request.Headers.GetValues("X-Client-Type").FirstOrDefault();
            var _build = request.Headers.GetValues("X-Client-Build").FirstOrDefault();
            var _system = request.Headers.GetValues("X-Client-System").FirstOrDefault();
            var _code = request.Headers.GetValues("X-Language-Code").FirstOrDefault();
            var _client = request.Headers.GetValues("X-Client").FirstOrDefault();
            var _clientSource = request.Headers.GetValues("X-Client-Source").FirstOrDefault();
            var _clientSignature = request.Headers.GetValues("X-Client-Signature").FirstOrDefault();
            var _clientTimestamp = request.Headers.GetValues("X-Client-Timestamp").FirstOrDefault();
            var _clientNonce = request.Headers.GetValues("X-Client-Nonce").FirstOrDefault();

            _requestHeader += "Accept:" + _accept + "\r\n" +
                "X-Client-Model:" + _model + "\r\n" +
                "X-Client-Version:" + _version + "\r\n" +
                "X-Client-Type:" + _type + "\r\n" +
                "X-Client-Build:" + _build + "\r\n" +
                "X-Client-System:" + _system + "\r\n" +
                "X-Language-Code:" + _code + "\r\n" +
                "X-Client:" + _client + "\r\n" +
                "X-Client-Source:" + _clientSource + "\r\n" +
                "X-Client-Signature:" + _clientSignature + "\r\n" +
                "X-Client-Timestamp:" + _clientTimestamp + "\r\n" +
                "X-Client-Nonce:" + _clientNonce + "\r\n";

            try {
                using (POKERDataContext _dc = new POKERDataContext(__cs)) {
                    _dc.CommandTimeout = 45;
                    var _tel = pRt.TelCode + "-" + pRt.Tel;
                    var _captchaType = "";
                    List<GetPokerLoginAccountLstResult> _lst = new List<GetPokerLoginAccountLstResult>();
                    TokenHelper _token = new TokenHelper();

                    List<SetProcessDeviceIdentityMappingResult> _lstByDeviceID = new List<SetProcessDeviceIdentityMappingResult>();
                    List<SetProcessDeviceIdentityMappingRt> _lstByDeviceIDLst = new List<SetProcessDeviceIdentityMappingRt>();
                    _lstByDeviceIDLst.Add(new SetProcessDeviceIdentityMappingRt() {
                        IdentityType = "POKER",
                        ReferTable = "",
                        ReferRID = 0,
                        Tel = pRt.Tel,
                        DialCode = pRt.TelCode,
                        Model = _model,
                        DeviceID = _client,
                        RecStatus = 'A',
                        UpdBy = 0,
                        UpdDt = DateTime.UtcNow.AddHours(8),
                        CrtBy = 0,
                        CrtTimestamp = DateTime.UtcNow.AddHours(8)
                    });

                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetProcessDeviceIdentityMappingRt>(_lstByDeviceIDLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _lstByDeviceID = _dc.SetProcessDeviceIdentityMapping(pXML, "CHECK", 0, 0, null, ref _errCode, ref _errMsg).ToList();
                    if (_lstByDeviceID.Count() > 0) {
                        _captchaType = "NONE";
                    } else {
                        _captchaType = "OPT";
                    }
                    _lst = _dc.GetPokerLoginAccountLst(_tel, "").ToList();
                    if (_lst.Count > 0) {
                        _rp = new GetPokerPlayerByTelRp() {
                            ID = 0,
                            Token = _token.GenToken(new TokenInfo { Tel = pRt.Tel, TelCode = pRt.TelCode, Source = pRt.Source, CreatedAt = DateTime.UtcNow.AddHours(8) }),
                            IsTemporaryPassword = false,
                            IsActive = true,
                            IsResetPassword = false,
                            User = null,
                            BindUserCount = _lst.Count(),
                            AuthID = null,
                            AgentID = null,
                            ActiveStatus = "A",
                            ActiveCode = "",
                            CaptchaType = _captchaType
                        };
                        _rp.code = "200";
                        _rp.msg = "Success";
                    } else {
                        _rp.code = "999";
                        _rp.msg = "Failed";
                    }
                }
            } catch (Exception _ex) {
                _rp.code = "999";
                _rp.msg = _ex.Message;
            }
            Logging("mobile", _now, _requestHeader, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0);
            return _rp;
        }


        //4.8 login
        public GetPokerLoginAccountRp GetPokerLoginAccount(GetPokerLoginAccountRt pRt, HttpRequestMessage request) {
            GetPokerLoginAccountRp _rp = new GetPokerLoginAccountRp();
            string _requestHeader = "";
            DateTime _now = DateTime.UtcNow;
            bool _loginValid = false;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            var _accept = request.Headers.GetValues("Accept").FirstOrDefault();
            var _model = request.Headers.GetValues("X-Client-Model").FirstOrDefault();
            var _version = request.Headers.GetValues("X-Client-Version").FirstOrDefault();
            var _type = request.Headers.GetValues("X-Client-Type").FirstOrDefault();
            var _build = request.Headers.GetValues("X-Client-Build").FirstOrDefault();
            var _system = request.Headers.GetValues("X-Client-System").FirstOrDefault();
            var _code = request.Headers.GetValues("X-Language-Code").FirstOrDefault();
            var _client = request.Headers.GetValues("X-Client").FirstOrDefault();
            var _clientSource = request.Headers.GetValues("X-Client-Source").FirstOrDefault();
            var _clientSignature = request.Headers.GetValues("X-Client-Signature").FirstOrDefault();
            var _clientTimestamp = request.Headers.GetValues("X-Client-Timestamp").FirstOrDefault();
            var _clientNonce = request.Headers.GetValues("X-Client-Nonce").FirstOrDefault();
            var _authorization = request.Headers.GetValues("Authorization").FirstOrDefault();

            _requestHeader += "Accept:" + _accept + "\r\n" +
                "X-Client-Model:" + _model + "\r\n" +
                "X-Client-Version:" + _version + "\r\n" +
                "X-Client-Type:" + _type + "\r\n" +
                "X-Client-Build:" + _build + "\r\n" +
                "X-Client-System:" + _system + "\r\n" +
                "X-Language-Code:" + _code + "\r\n" +
                "X-Client:" + _client + "\r\n" +
                "X-Client-Source:" + _clientSource + "\r\n" +
                "X-Client-Signature:" + _clientSignature + "\r\n" +
                "X-Client-Timestamp:" + _clientTimestamp + "\r\n" +
                "X-Client-Nonce:" + _clientNonce + "\r\n" +
                "Authorization:" + _authorization + "\r\n"
                ;

            try {
                using (POKERDataContext _dc = new POKERDataContext(__cs)) {
                    _dc.CommandTimeout = 45;
                    TokenHelper _token = new TokenHelper();
                    TokenInfo _tokenInfo = new TokenInfo();
                    _tokenInfo = _token.DecodeToken(_authorization.Replace("Bearer ", ""));


                    List<SetProcessDeviceIdentityMappingResult> _lstByDeviceID = new List<SetProcessDeviceIdentityMappingResult>();
                    List<SetProcessDeviceIdentityMappingRt> _lstByDeviceIDLst = new List<SetProcessDeviceIdentityMappingRt>();
                    _lstByDeviceIDLst.Add(new SetProcessDeviceIdentityMappingRt() {
                        IdentityType = "POKER",
                        ReferTable = "",
                        ReferRID = 0,
                        Tel = _tokenInfo.Tel,
                        DialCode = _tokenInfo.TelCode,
                        Model = _model,
                        DeviceID = _client,
                        RecStatus = 'A',
                        UpdBy = 0,
                        UpdDt = DateTime.UtcNow.AddHours(8),
                        CrtBy = 0,
                        CrtTimestamp = DateTime.UtcNow.AddHours(8)
                    });

                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetProcessDeviceIdentityMappingRt>(_lstByDeviceIDLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _lstByDeviceID = _dc.SetProcessDeviceIdentityMapping(pXML, "CHECK", 0, 0, null, ref _errCode, ref _errMsg).ToList();
                    if (_lstByDeviceID.Count() > 0) {
                        _loginValid = true;
                    } else if (pRt.ActiveDevice) {
                        _loginValid = true;
                        _lstByDeviceID = _dc.SetProcessDeviceIdentityMapping(pXML, "SET", 0, 0, null, ref _errCode, ref _errMsg).ToList();
                    } else if (!string.IsNullOrEmpty(pRt.OPT)) {
                        List<SetProcessPokerOTPResult> _lst = new List<SetProcessPokerOTPResult>();
                        _lst = _dc.SetProcessPokerOTP(0, _tokenInfo.TelCode, _tokenInfo.Tel, "CHECK", Convert.ToInt32(pRt.OPT), pRt.Captcha, ref _errCode, ref _errMsg).ToList();
                        if (_lst.Count() > 0) {
                            _loginValid = true;
                            _lstByDeviceID = _dc.SetProcessDeviceIdentityMapping(pXML, "SET", 0, 0, null, ref _errCode, ref _errMsg).ToList();
                        }
                    }


                    if (_loginValid) {
                        List<UserItem> _tmpUsers = new List<UserItem>();
                        var _tel = _tokenInfo.TelCode + "-" + _tokenInfo.Tel;
                        List<GetPokerLoginAccountLstResult> _lst = new List<GetPokerLoginAccountLstResult>();
                        _lst = _dc.GetPokerLoginAccountLst(_tel, pRt.Password).ToList();
                        if (_lst.Count > 0) {
                            foreach (GetPokerLoginAccountLstResult item in _lst) {
                                _tmpUsers.Add(new UserItem() {
                                    ID = item.RowID,
                                    Status = "N",
                                    MemberID = 0,
                                    AgentType = item.AgentType,
                                    AgentCode = item.AgentCode,
                                    OldAgentCode = "",
                                    AgentCodeIn = item.AgentCodeIn,
                                    AgentCnName = item.AgentCName,
                                    AgentEnName = item.AgentEName,
                                    AccountTypeName = item.AccountTypeName,
                                    AgentTiers = "",
                                    CardNo = "",
                                    Active = item.ActiveStatus == "A" ? true : false,
                                    MobileID = 0,
                                    IsResetPassword = false,
                                    IsSame = false,
                                    MatchDynamicPassword = false,
                                    ActiveStatus = item.ActiveStatus,
                                    Members = null
                                });
                            }

                            _rp.ID = 0;
                            _rp.Status = "N";
                            _rp.Users = _tmpUsers;
                            _tokenInfo.CreatedAt = DateTime.UtcNow.AddHours(8);
                            _rp.Token = _token.GenToken(_tokenInfo);

                            _rp.code = "200";
                            _rp.msg = "Success";
                        } else {
                            _rp.code = "999";
                            _rp.msg = "Failed";
                        }
                    } else {
                        _rp.code = "999";
                        _rp.msg = "Failed";
                    }

                }
            } catch (Exception _ex) {
                _rp.code = "999";
                _rp.msg = _ex.Message;
            }
            Logging("login", _now, _requestHeader, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0);
            return _rp;
        }


        //4.9 switchAccount
        public GetPokerSwitchAccountInfoRp GetPokerSwitchAccountInfo(GetPokerSwitchAccountInfoRt pRt, HttpRequestMessage request) {
            GetPokerSwitchAccountInfoRp _rp = new GetPokerSwitchAccountInfoRp();
            string _requestHeader = "";
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            var _accept = request.Headers.GetValues("Accept").FirstOrDefault();
            var _model = request.Headers.GetValues("X-Client-Model").FirstOrDefault();
            var _version = request.Headers.GetValues("X-Client-Version").FirstOrDefault();
            var _type = request.Headers.GetValues("X-Client-Type").FirstOrDefault();
            var _build = request.Headers.GetValues("X-Client-Build").FirstOrDefault();
            var _system = request.Headers.GetValues("X-Client-System").FirstOrDefault();
            var _code = request.Headers.GetValues("X-Language-Code").FirstOrDefault();
            var _client = request.Headers.GetValues("X-Client").FirstOrDefault();
            var _clientSource = request.Headers.GetValues("X-Client-Source").FirstOrDefault();
            var _clientSignature = request.Headers.GetValues("X-Client-Signature").FirstOrDefault();
            var _clientTimestamp = request.Headers.GetValues("X-Client-Timestamp").FirstOrDefault();
            var _clientNonce = request.Headers.GetValues("X-Client-Nonce").FirstOrDefault();
            var _authorization = request.Headers.GetValues("Authorization").FirstOrDefault();

            _requestHeader += "Accept:" + _accept + "\r\n" +
               "X-Client-Model:" + _model + "\r\n" +
               "X-Client-Version:" + _version + "\r\n" +
               "X-Client-Type:" + _type + "\r\n" +
               "X-Client-Build:" + _build + "\r\n" +
               "X-Client-System:" + _system + "\r\n" +
               "X-Language-Code:" + _code + "\r\n" +
               "X-Client:" + _client + "\r\n" +
               "X-Client-Source:" + _clientSource + "\r\n" +
               "X-Client-Signature:" + _clientSignature + "\r\n" +
               "X-Client-Timestamp:" + _clientTimestamp + "\r\n" +
               "X-Client-Nonce:" + _clientNonce + "\r\n" +
               "Authorization:" + _authorization + "\r\n"
               ;

            try {
                using (POKERDataContext _dc = new POKERDataContext(__cs)) {
                    _dc.CommandTimeout = 45;
                    TokenHelper _token = new TokenHelper();
                    TokenInfo _tokenInfo = new TokenInfo();
                    List<UserItem> _tmpUsers = new List<UserItem>();
                    CurrentUserItem _tmpcurrUser = new CurrentUserItem();

                    _tokenInfo = _token.DecodeToken(_authorization.Replace("Bearer ", ""));

                    var _tel = _tokenInfo.TelCode + "-" + _tokenInfo.Tel;
                    List<GetPokerLoginAccountLstResult> _lst = new List<GetPokerLoginAccountLstResult>();
                    _lst = _dc.GetPokerLoginAccountLst(_tel, pRt.Password).ToList();
                    if (_lst.Count > 0) {

                        GetPokerLoginAccountLstResult _currentUser = _lst.Where(q => q.RowID == pRt.AgentID).FirstOrDefault();
                        _tmpcurrUser = new CurrentUserItem() {
                            ID = _currentUser.RowID,
                            TgMemberID = 0,
                            TgMemberNo = "",
                            AcsID = _currentUser.AgentCodeIn,
                            Sex = _currentUser.Sex,
                            MemberID = 0,
                            AgentType = _currentUser.AgentType,
                            UserType = "",
                            AgentCodeIn = _currentUser.AgentCodeIn,
                            AgentCode = _currentUser.AgentCode,
                            OldAgentCode = "",
                            AgentCnName = _currentUser.AgentCName,
                            AgentEnName = _currentUser.AgentEName,
                            AvatarUrl = "",
                            AccountTypeName = _currentUser.AccountTypeName,
                            AgentTiers = "",
                            CardNo = "",
                            AuthID = null,
                            Permissions = null,
                            Albumbadge = 0,
                            Chatbadge = 0,
                            CanIvr = false,
                            CanSetIvr = false,
                            CanResetIvr = false
                        };


                        foreach (GetPokerLoginAccountLstResult item in _lst) {
                            _tmpUsers.Add(new UserItem() {
                                ID = item.RowID,
                                Status = "N",
                                MemberID = 0,
                                AgentType = item.AgentType,
                                AgentCode = item.AgentCode,
                                OldAgentCode = "",
                                AgentCodeIn = item.AgentCodeIn,
                                AgentCnName = item.AgentCName,
                                AgentEnName = item.AgentEName,
                                AccountTypeName = item.AccountTypeName,
                                AgentTiers = "",
                                CardNo = "",
                                Active = item.ActiveStatus == "A" ? true : false,
                                MobileID = 0,
                                IsResetPassword = false,
                                IsSame = false,
                                MatchDynamicPassword = false,
                                ActiveStatus = item.ActiveStatus,
                                Members = null
                            });
                        }

                        _rp.ID = 0;
                        _rp.Status = "N";
                        _rp.Tel = _tokenInfo.Tel;
                        _rp.TelCode = _tokenInfo.TelCode;
                        _rp.ChatIdentifier = "";
                        _rp.AccountType = "";
                        _rp.AccreditActivity = "";
                        _rp.CurrentAccount = _tmpcurrUser;
                        _rp.Users = _tmpUsers;
                        _tokenInfo.CreatedAt = DateTime.UtcNow.AddHours(8);
                        _rp.Token = _token.GenToken(_tokenInfo);


                        _rp.code = "200";
                        _rp.msg = "Success";
                    } else {
                        _rp.code = "999";
                        _rp.msg = "Failed";
                    }
                }
            } catch (Exception _ex) {
                _rp.code = "999";
                _rp.msg = _ex.Message;
            }
            Logging("switchAccount", _now, _requestHeader, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0);
            return _rp;
        }


        //4.7 oneTimePassword
        public GetOneTimePasswordRp GetOneTimePassword(HttpRequestMessage request) {
            GetOneTimePasswordRp _rp = new GetOneTimePasswordRp();
            string _requestHeader = "";
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            var _accept = request.Headers.GetValues("Accept").FirstOrDefault();
            var _model = request.Headers.GetValues("X-Client-Model").FirstOrDefault();
            var _version = request.Headers.GetValues("X-Client-Version").FirstOrDefault();
            var _type = request.Headers.GetValues("X-Client-Type").FirstOrDefault();
            var _build = request.Headers.GetValues("X-Client-Build").FirstOrDefault();
            var _system = request.Headers.GetValues("X-Client-System").FirstOrDefault();
            var _code = request.Headers.GetValues("X-Language-Code").FirstOrDefault();
            var _client = request.Headers.GetValues("X-Client").FirstOrDefault();
            var _clientSource = request.Headers.GetValues("X-Client-Source").FirstOrDefault();
            var _clientSignature = request.Headers.GetValues("X-Client-Signature").FirstOrDefault();
            var _clientTimestamp = request.Headers.GetValues("X-Client-Timestamp").FirstOrDefault();
            var _clientNonce = request.Headers.GetValues("X-Client-Nonce").FirstOrDefault();
            var _authorization = request.Headers.GetValues("Authorization").FirstOrDefault();

            _requestHeader += "Accept:" + _accept + "\r\n" +
               "X-Client-Model:" + _model + "\r\n" +
               "X-Client-Version:" + _version + "\r\n" +
               "X-Client-Type:" + _type + "\r\n" +
               "X-Client-Build:" + _build + "\r\n" +
               "X-Client-System:" + _system + "\r\n" +
               "X-Language-Code:" + _code + "\r\n" +
               "X-Client:" + _client + "\r\n" +
               "X-Client-Source:" + _clientSource + "\r\n" +
               "X-Client-Signature:" + _clientSignature + "\r\n" +
               "X-Client-Timestamp:" + _clientTimestamp + "\r\n" +
               "X-Client-Nonce:" + _clientNonce + "\r\n" +
               "Authorization:" + _authorization + "\r\n"
               ;

            try {
                using (POKERDataContext _dc = new POKERDataContext(__cs)) {
                    _dc.CommandTimeout = 45;
                    List<SetProcessPokerOTPResult> _lst = new List<SetProcessPokerOTPResult>();
                    TokenHelper _token = new TokenHelper();
                    TokenInfo _tokenInfo = _token.DecodeToken(_authorization.Replace("Bearer ", ""));

                    //var _tel = _tokenInfo.TelCode + "-" + _tokenInfo.Tel;
                    _lst = _dc.SetProcessPokerOTP(0, _tokenInfo.TelCode, _tokenInfo.Tel, "SET", 0, "", ref _errCode, ref _errMsg).ToList();

                    if (_lst.Count > 0) {
                        _rp.OPT = _lst.FirstOrDefault().OneTimePassword ?? 0;
                        _rp.code = "200";
                        _rp.msg = "Success";
                    } else {
                        _rp.code = _errCode.ToString();
                        _rp.msg = _errMsg;
                    }
                }
            } catch (Exception _ex) {
                _rp.code = "999";
                _rp.msg = _ex.Message;
            }
            Logging("oneTimePassword", _now, _requestHeader, "", JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0);
            return _rp;
        }

        private byte[] GenerateImage2(string finalString) {
            ////////////////////////
            int iHeight = 80;
            int iWidth = 190;

            Random oRandom = new Random();

            int[] aBackgroundNoiseColor = new int[] { 150, 150, 150 };
            int[] aTextColor = new int[] { 0, 0, 0 };
            int[] aFontEmSizes = new int[] { 20 };

            string[] aFontNames = new string[]
            {
                "Comic Sans MS",
                "Arial",
                "Times New Roman",
                "Georgia",
                "Verdana",
                "Geneva"
            };
            System.Drawing.FontStyle[] aFontStyles = new System.Drawing.FontStyle[]
            {
                System.Drawing.FontStyle.Bold,
                System.Drawing.FontStyle.Italic,
                System.Drawing.FontStyle.Regular,
                System.Drawing.FontStyle.Strikeout,
                System.Drawing.FontStyle.Underline
            };
            //HatchStyle[] aHatchStyles = new HatchStyle[]
            //{
            //    HatchStyle.BackwardDiagonal, HatchStyle.Cross,
            //       HatchStyle.DashedDownwardDiagonal, HatchStyle.DashedHorizontal,
            //    HatchStyle.DashedUpwardDiagonal, HatchStyle.DashedVertical,
            //       HatchStyle.DiagonalBrick, HatchStyle.DiagonalCross,
            //    HatchStyle.Divot, HatchStyle.DottedDiamond, HatchStyle.DottedGrid,
            //       HatchStyle.ForwardDiagonal, HatchStyle.Horizontal,
            //    HatchStyle.HorizontalBrick, HatchStyle.LargeCheckerBoard,
            //       HatchStyle.LargeConfetti, HatchStyle.LargeGrid,
            //    HatchStyle.LightDownwardDiagonal, HatchStyle.LightHorizontal,
            //       HatchStyle.LightUpwardDiagonal, HatchStyle.LightVertical,
            //    HatchStyle.Max, HatchStyle.Min, HatchStyle.NarrowHorizontal,
            //       HatchStyle.NarrowVertical, HatchStyle.OutlinedDiamond,
            //    HatchStyle.Plaid, HatchStyle.Shingle, HatchStyle.SmallCheckerBoard,
            //       HatchStyle.SmallConfetti, HatchStyle.SmallGrid,
            //    HatchStyle.SolidDiamond, HatchStyle.Sphere, HatchStyle.Trellis,
            //       HatchStyle.Vertical, HatchStyle.Wave, HatchStyle.Weave,
            //    HatchStyle.WideDownwardDiagonal, HatchStyle.WideUpwardDiagonal, HatchStyle.ZigZag
            //};

            //Get Captcha in Session
            string sCaptchaText = finalString;

            //Creates an output Bitmap
            Bitmap oOutputBitmap = new Bitmap(iWidth, iHeight);
            Graphics oGraphics = Graphics.FromImage(oOutputBitmap);
            oGraphics.TextRenderingHint = TextRenderingHint.AntiAlias;

            //Create a Drawing area
            RectangleF oRectangleF = new RectangleF(0, 0, iWidth, iHeight);
            System.Drawing.Brush oBrush = default(System.Drawing.Brush);

            //Draw background (Lighter colors RGB 100 to 255)
            ////oBrush = new HatchBrush(aHatchStyles[oRandom.Next
            ////    (aHatchStyles.Length - 1)], System.Drawing.Color.FromArgb((oRandom.Next(100, 255)),
            ////    (oRandom.Next(100, 255)), (oRandom.Next(100, 255))), System.Drawing.Color.White);
            ////oGraphics.FillRectangle(oBrush, oRectangleF);

            System.Drawing.Drawing2D.Matrix oMatrix = new System.Drawing.Drawing2D.Matrix();
            int i = 0;
            for (i = 0; i <= sCaptchaText.Length - 1; i++) {
                oMatrix.Reset();
                int iChars = sCaptchaText.Length;
                int x = iWidth / (iChars + 1) * i;
                int y = iHeight / 2;

                //Rotate text Random
                oMatrix.RotateAt(oRandom.Next(0, 0), new PointF(x, y));
                oGraphics.Transform = oMatrix;

                //Draw the letters with Random Font Type, Size and Color
                oGraphics.DrawString
                (
                //Text
                sCaptchaText.Substring(i, 1),
                //Random Font Name and Style
                new Font(aFontNames[oRandom.Next(aFontNames.Length - 1)],
                   aFontEmSizes[oRandom.Next(aFontEmSizes.Length - 1)],
                   aFontStyles[oRandom.Next(aFontStyles.Length - 1)]),
                //Random Color (Darker colors RGB 0 to 100)
                new SolidBrush(System.Drawing.Color.Red),
                x,
                y//oRandom.Next(10, 40)
                );
                oGraphics.ResetTransform();
            }

            MemoryStream oMemoryStream = new MemoryStream();
            oOutputBitmap.Save(oMemoryStream, System.Drawing.Imaging.ImageFormat.Png);
            byte[] oBytes = oMemoryStream.GetBuffer();

            oOutputBitmap.Dispose();
            oMemoryStream.Close();

            return oBytes;
        }
    }
}
