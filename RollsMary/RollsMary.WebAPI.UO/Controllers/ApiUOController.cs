using System;
using System.Collections.Generic;
using System.Web.Http;
using RollsMary.WebAPI.UO.Models;

using RollsMary.Data.Infos.WebApi;
using RollsMary.Data.DataContext.WebApiContext;
using RollsMary.Data.RequestModels.WebApi;

using Newtonsoft.Json;

namespace RollsMary.WebAPI.UO.Controllers {

    [RoutePrefix("ApiUO/1.0")]
    public class ApiUOController : ApiController
    {
        WebApiInfo _webApiInfo = new WebApiInfo();
        private string __errMsg = string.Empty;


        [Route("GetAgentSummary")]
        [HttpPost]
        public AgentSummaryLst GetAgentSummary(string pData) {
            AgentSummaryLst _rtn = new AgentSummaryLst();
            List<AgentSummary> _list = new List<AgentSummary>();
            try {

                GetUoAgentSummaryRt _rp = JsonConvert.DeserializeObject<GetUoAgentSummaryRt>(pData);

                List<GetUoAgentSummaryResult> _resultLst = _webApiInfo.GetUoAgentSummary(_rp, ref __errMsg);
                foreach (GetUoAgentSummaryResult _m in _resultLst) {
                    _list.Add(new AgentSummary() {
                        agent_codein = _m.wAgentCodeIn,
                        currency_code  = _m.wCurrCode,
                        marker = _m.wIOU ?? 0,
                        marker_overdue = _m.wIOUOverdue ?? 0,
                        penalty_interest = _m.wIOUPenalty ?? 0,
                        saving_balance = _m.wChipB ?? 0,
                        monthly_deposit = _m.wMthInterestAmt ?? 0,
                        commission = _m.wComm ?? 0,
                        rolling_self = _m.wRoll ?? 0,
                        rolling_sub = _m.wRollDnLvl ?? 0,
                        points_share = _m.wDrinkShare ?? 0,
                        points_nonshare = _m.wDrinkNonShare ?? 0,
                        points_bonus = _m.wBonusPoint ?? 0,
                        win_loss_self = _m.wWinLoss ?? 0,
                        win_loss_sub = _m.wWinLossDnLvl ?? 0,
                        expense = _m.wExp ?? 0
                    });
                }

                _rtn.data = _list;
                _rtn.wSuccess = true;
                _rtn.wMsg = "";

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        [Route("GetAgentSummaryDetail")]
        [HttpPost]
        public AgentSummaryDtlLst GetAgentSummaryDetail(string pData) {
            AgentSummaryDtlLst _rtn = new AgentSummaryDtlLst();
            List<AgentSummaryDtl> _list = new List<AgentSummaryDtl>();
            try {

                GetUoAgentSummaryDtlRt _rp = JsonConvert.DeserializeObject<GetUoAgentSummaryDtlRt>(pData);

                List<GetUoAgentSummaryDtlResult> _resultLst = _webApiInfo.GetUoAgentSummaryDtl(_rp, ref __errMsg);

                foreach (GetUoAgentSummaryDtlResult _m in _resultLst) {
                    _list.Add(new AgentSummaryDtl() {
                        agent_code = _m.wAgentCode,
                        agent_codein = _m.wAgentCodeIn,
                        agent_name = _m.wAgentCName,
                        currency_code = _m.wCurrCode,
                        currency_name = _m.wCurrCName,
                        amount = _m.wAmt ?? 0,
                        date = _m.wDate
                    });
                }

                _rtn.data = _list;
                _rtn.wSuccess = true;

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        [Route("GetShareRollingRank")]
        [HttpPost]
        public ShareRollingRankLst GetShareRollingRank(string pData) {
            ShareRollingRankLst _rtn = new ShareRollingRankLst();
            List<ShareRollingRank> _list = new List<ShareRollingRank>();
            try {

                GetUoShareGrpRollingRankRt _rp = JsonConvert.DeserializeObject<GetUoShareGrpRollingRankRt>(pData);

                List<GetUoShareGrpRollingRankResult> _resultLst = _webApiInfo.GetUoShareGrpRollingRank(_rp, ref __errMsg);

                foreach (GetUoShareGrpRollingRankResult _m in _resultLst) {
                    _list.Add(new ShareRollingRank() {
                        rank = _m.wRank ?? 0,
                        share_group = _m.wShareGrpName,
                        share_name = _m.wShareCName,
                        rolling = _m.wRoll ?? 0
                    });
                }

                _rtn.data = _list;
                _rtn.wSuccess = true;

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        [Route("GetAgentRollingRank")]
        [HttpPost]
        public AgentRollingRankLst GetAgentRollingRank(string pData) {
            AgentRollingRankLst _rtn = new AgentRollingRankLst();
            List<AgentRollingRank> _list = new List<AgentRollingRank>();
            try {

                GetUoAgentRollingRankRt _rp = JsonConvert.DeserializeObject<GetUoAgentRollingRankRt>(pData);

                List<GetUoAgentRollingRankResult> _resultLst = _webApiInfo.GetUoAgentRollingRank(_rp, ref __errMsg);

                foreach (GetUoAgentRollingRankResult _m in _resultLst) {
                    _list.Add(new AgentRollingRank() {
                        rank = _m.wRank ?? 0,
                        agent_code = _m.wAgentCode,
                        agent_codein = _m.wAgentCodeIn,
                        agent_name = _m.wAgentCName,
                        rolling = _m.wRoll ?? 0
                    });
                }

                _rtn.data = _list;
                _rtn.wSuccess = true;

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        [Route("GetAgentActiveRank")]
        [HttpPost]
        public AgentCheckInRankLst GetUoAgentCheckInRank(string pData) {
            AgentCheckInRankLst _rtn = new AgentCheckInRankLst();
            List<AgentCheckInRank> _list = new List<AgentCheckInRank>();
            try {

                GetUoAgentCheckInRankRt _rp = JsonConvert.DeserializeObject<GetUoAgentCheckInRankRt>(pData);

                List<GetUoAgentCheckInRankResult> _resultLst = _webApiInfo.GetUoAgentCheckInRank(_rp, ref __errMsg);

                foreach (GetUoAgentCheckInRankResult _m in _resultLst) {
                    _list.Add(new AgentCheckInRank() {
                        rank = _m.wRank ?? 0,
                        agent_code = _m.wAgentCode,
                        agent_codein = _m.wAgentCodeIn,
                        agent_name = _m.wAgentCName,
                        checkin_count = _m.wCheckInCnt ?? 0
                    });
                }

                _rtn.data = _list;
                _rtn.wSuccess = true;

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        [Route("GetAgentWinlossRank")]
        [HttpPost]
        public AgentWinlossRankLst GetUoAgentWinlossRank(string pData) {
            AgentWinlossRankLst _rtn = new AgentWinlossRankLst();
            List<AgentWinlossRank> _list = new List<AgentWinlossRank>();
            try {

                GetUoAgentWinlossRankRt _rp = JsonConvert.DeserializeObject<GetUoAgentWinlossRankRt>(pData);

                List<GetUoAgentWinLossRankResult> _resultLst = _webApiInfo.GetUoAgentWinlossRank(_rp, ref __errMsg);

                foreach (GetUoAgentWinLossRankResult _m in _resultLst) {
                    _list.Add(new AgentWinlossRank() {
                        rank = _m.wRank ?? 0,
                        agent_code = _m.wAgentCode,
                        agent_codein = _m.wAgentCodeIn,
                        agent_name = _m.wAgentCName,
                        win_loss = _m.wWinLoss ?? 0
                    });
                }

                _rtn.data = _list;
                _rtn.wSuccess = true;

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        [Route("GetAgentMarkerRank")]
        [HttpPost]
        public AgentIOURankLst GetUoAgentIOURank(string pData) {
            AgentIOURankLst _rtn = new AgentIOURankLst();
            List<AgentIOURank> _list = new List<AgentIOURank>();
            try {

                GetUoAgentIOURankRt _rp = JsonConvert.DeserializeObject<GetUoAgentIOURankRt>(pData);

                List<GetUoAgentIOURankResult> _resultLst = _webApiInfo.GetUoAgentIOURank(_rp, ref __errMsg);

                foreach (GetUoAgentIOURankResult _m in _resultLst) {
                    _list.Add(new AgentIOURank() {
                        rank = _m.wRank ?? 0,
                        agent_code = _m.wAgentCode,
                        agent_codein = _m.wAgentCodeIn,
                        agent_name = _m.wAgentCName,
                        marker = _m.wIOU ?? 0
                    });
                }

                _rtn.data = _list;
                _rtn.wSuccess = true;

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }
    }
}
