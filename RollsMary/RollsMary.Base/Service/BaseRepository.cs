using System;
using System.Data.Linq;
using System.Linq;
using System.Threading.Tasks;
using RollsMary.Base.BaseService;
using RollsMary.Share.Global;

namespace RollsMary.Base.Service {

    public class BaseRepository : IBaseRepository {

        private BaseServiceClient CreateClient() {
            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            BaseServiceClient _client = new BaseServiceClient(_certBaseBinding, ConnectionSet.BaseEndpointAddress);
            Share.Utils.ConfigureCustomBinding<IBaseService>(_client);
            return _client;
        }

        public GetCheckActionAuthorityRp GetCheckActionAuthority(GetCheckActionAuthorityRt pRt) {
            GetCheckActionAuthorityRp _rtn = new GetCheckActionAuthorityRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCheckActionAuthority(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GeteSettleTranAdditionalFeeRp> GeteSettleTranAdditionalFee(GeteSettleTranAdditionalFeeRt pRt) {
            GeteSettleTranAdditionalFeeRp _rtn = new GeteSettleTranAdditionalFeeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GeteSettleTranAdditionalFeeAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }


        public async Task<GetCheckActionAuthorityRp> GetCheckActionAuthorityAsync(GetCheckActionAuthorityRt pRt) {
            GetCheckActionAuthorityRp _rtn = new GetCheckActionAuthorityRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCheckActionAuthorityAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }


        public async Task<GetRecentAgentBenefitsListV2Rp> GetRecentAgentBenefitsListV2(GetRecentAgentBenefitsListV2Rt pRt) {
            GetRecentAgentBenefitsListV2Rp _rtn = new GetRecentAgentBenefitsListV2Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRecentAgentBenefitsListV2Async(pRt);
                } catch (Exception ex) {
                    throw;
                }
            }
            return _rtn;
        }
        public GetAgentByAgentCodeUCRp GetAgentByAgentCodeUC(GetAgentByAgentCodeUCRt pGetAgentByAgentCodeUCRt) {
            GetAgentByAgentCodeUCRp _rtn = new GetAgentByAgentCodeUCRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentByAgentCodeUC(pGetAgentByAgentCodeUCRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }



        public async Task<GetAgentByAgentCodeUCRp> GetAgentByAgentCodeUCAsync(GetAgentByAgentCodeUCRt pGetAgentByAgentCodeUCRt) {
            GetAgentByAgentCodeUCRp _rtn = new GetAgentByAgentCodeUCRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentByAgentCodeUCAsync(pGetAgentByAgentCodeUCRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetAgentFurtherInfoByAgentCodeUCRp GetAgentFurtherInfoByAgentCodeUC(GetAgentFurtherInfoByAgentCodeUCRt pGetAgentFurtherInfoByAgentCodeUCRt) {
            GetAgentFurtherInfoByAgentCodeUCRp _rtn = new GetAgentFurtherInfoByAgentCodeUCRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentFurtherInfoByAgentCodeUC(pGetAgentFurtherInfoByAgentCodeUCRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentFurtherInfoByAgentCodeUCRp> GetAgentFurtherInfoByAgentCodeUCAsync(GetAgentFurtherInfoByAgentCodeUCRt pGetAgentFurtherInfoByAgentCodeUCRt) {
            GetAgentFurtherInfoByAgentCodeUCRp _rtn = new GetAgentFurtherInfoByAgentCodeUCRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentFurtherInfoByAgentCodeUCAsync(pGetAgentFurtherInfoByAgentCodeUCRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetTeamMemberList_BaseRp GetTeamMemberList_Base(GetTeamMemberList_BaseRt pRt) {
            GetTeamMemberList_BaseRp _rtn = new GetTeamMemberList_BaseRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.GetTeamMemberList_Base(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }
        public GetTeamList_BaseRp GetTeamList_Base(GetTeamList_BaseRt pRt) {
            GetTeamList_BaseRp _rtn = new GetTeamList_BaseRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.GetTeamList_Base(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }
        public async Task<GetCustomerUCRp> GetCustomerUCAsync(GetCustomerUCRt pGetCustomerUCRt) {
            GetCustomerUCRp _rtn = new GetCustomerUCRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCustomerUCAsync(pGetCustomerUCRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetDocumentByRowIDRp> GetDocumentByRowIDAsync(GetDocumentByRowIDRt pGetDocumentRt) {
            GetDocumentByRowIDRp _rtn = new GetDocumentByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetDocumentByRowIDAsync(pGetDocumentRt);
                    if (_rtn.wLst != null) {
                        byte[][] _wByteFileLst = new byte[_rtn.wLst.Count()][];
                        int i = 0;
                        foreach (GetDocumentByRowIDResult wResult in _rtn.wLst) {
                            Binary bin = wResult.wFileData;
                            _wByteFileLst[i] = bin.ToArray();
                            i++;
                        }
                        _rtn.wByteFileLst = _wByteFileLst;
                    }
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public GetDocumentByRowIDRp GetDocumentByRowID(GetDocumentByRowIDRt pGetDocumentRt) {
            GetDocumentByRowIDRp _rtn = new GetDocumentByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetDocumentByRowID(pGetDocumentRt);
                    if (_rtn.wLst != null) {
                        byte[][] _wByteFileLst = new byte[_rtn.wLst.Count()][];
                        int i = 0;
                        foreach (GetDocumentByRowIDResult wResult in _rtn.wLst) {
                            Binary bin = wResult.wFileData;
                            _wByteFileLst[i] = bin.ToArray();
                            i++;
                        }
                        _rtn.wByteFileLst = _wByteFileLst;
                    }
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetDocumentByCategoryTypeRp> GetDocumentByCategoryTypeAsync(GetDocumentByCategoryTypeRt pGetDocumentByCategoryTypeRt) {
            GetDocumentByCategoryTypeRp _rtn = new GetDocumentByCategoryTypeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetDocumentByCategoryTypeAsync(pGetDocumentByCategoryTypeRt);
                    if (_rtn.wLst != null) {
                        byte[][] _wByteFileLst = new byte[_rtn.wLst.Count()][];
                        int i = 0;
                        foreach (GetDocumentByCategoryTypeResult wResult in _rtn.wLst) {
                            Binary bin = wResult.wFileData;
                            _wByteFileLst[i] = bin.ToArray();
                            wResult.wFileDataByte = bin.ToArray();
                            i++;
                        }
                        _rtn.wByteFileLst = _wByteFileLst;
                    }
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public GetDocumentByCategoryTypeRp GetDocumentByCategoryType(GetDocumentByCategoryTypeRt pGetDocumentByCategoryTypeRt) {
            GetDocumentByCategoryTypeRp _rtn = new GetDocumentByCategoryTypeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetDocumentByCategoryType(pGetDocumentByCategoryTypeRt);
                    if (_rtn.wLst != null) {
                        byte[][] _wByteFileLst = new byte[_rtn.wLst.Count()][];
                        int i = 0;
                        foreach (GetDocumentByCategoryTypeResult wResult in _rtn.wLst) {
                            Binary bin = wResult.wFileData;
                            _wByteFileLst[i] = bin.ToArray();
                            wResult.wFileDataByte = bin.ToArray();
                            i++;
                        }
                        _rtn.wByteFileLst = _wByteFileLst;
                    }
                } catch (Exception) {
                    throw;
                }
            }

            return _rtn;
        }

        public async Task<GetAgentInfoForRollingUCRp> GetAgentInfoForRollingUCAsync(GetAgentInfoForRollingUCRt pRt) {
            GetAgentInfoForRollingUCRp _rtn = new GetAgentInfoForRollingUCRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentInfoForRollingAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetAgentInfoForRollingUCRp GetAgentInfoForRollingUC(GetAgentInfoForRollingUCRt pRt) {
            GetAgentInfoForRollingUCRp _rtn = new GetAgentInfoForRollingUCRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentInfoForRolling(pRt);
                } catch (Exception) {
                    throw;
                }
            }

            return _rtn;
        }



        public async Task<GetAgentByAgentCodeRp> GetAgentByAgentCode(GetAgentByAgentCodeUCRt pRt) {
            GetAgentByAgentCodeRp _rtn = new GetAgentByAgentCodeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentByAgentCodeAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public GetAgentLock_ByRowIDRp GetAgentLock_ByRowID(GetByRowIdRt_Base pRt) {
            GetAgentLock_ByRowIDRp _rtn = new GetAgentLock_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentLock_ByRowID(pRt);
                } catch (Exception) {
                    throw;
                }
            }

            return _rtn;
        }

        public GetIVRAuthPersonRp GetIVRAuthPerson(GetIVRAuthPersonRt pRt) {
            GetIVRAuthPersonRp _rtn = new GetIVRAuthPersonRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetIVRAuthPerson(pRt);
                } catch (Exception) {
                    throw;
                }
            }

            return _rtn;
        }

        public GetAgent_ByKeyRp_Base GetAgent_ByKey(GetByAgentCodeIn_Base pRt) {
            GetAgent_ByKeyRp_Base _rtn = new GetAgent_ByKeyRp_Base();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgent_ByKey(pRt);
                } catch (Exception) {
                    throw;
                }
            }

            return _rtn;
        }

        public async Task<SetTransferCentreRp> SetTransferCentreAsync(SetTransferCentreRt pSetTransferCentreRt) {
            SetTransferCentreRp _rtn = new SetTransferCentreRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetTransferCentreAsync(pSetTransferCentreRt);
                } catch (Exception) {
                    throw;
                }
            }

            return _rtn;
        }

        public SetTransferCentreRp SetTransferCentre(SetTransferCentreRt pSetTransferCentreRt) {
            SetTransferCentreRp _rtn = new SetTransferCentreRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetTransferCentre(pSetTransferCentreRt);
                } catch (Exception) {
                    throw;
                }
            }

            return _rtn;
        }

        public SetAgentLockRp SetAgentLock(SetAgentLockRt pSetAgentLockRt) {
            SetAgentLockRp _rtn = new SetAgentLockRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetAgentLock(pSetAgentLockRt);
                } catch (Exception) {
                    throw;
                }
            }

            return _rtn;
        }

        public SetAgentRp_Base SetAgent(SetAgentRt_Base pSetAgentRt) {
            SetAgentRp_Base _rtn = new SetAgentRp_Base();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetAgent(pSetAgentRt);
                } catch (Exception) {
                    throw;
                }
            }

            return _rtn;
        }

        public async Task<SetDocumentRp> SetDocumentAsync(SetDocumentRt pSetDocumentRt) {
            SetDocumentRp _rtn = new SetDocumentRp();
            using (var _client = CreateClient()) {
                try {
                    string[] _fileExt = { "JPG", "JPEG", "PNG" };
                    if (pSetDocumentRt.pDocumentModel.Any()) {
                        if (_fileExt.Contains(pSetDocumentRt.pDocumentModel.FirstOrDefault().wDocExt.ToUpper()) && pSetDocumentRt.bActionType == 'I')
                            pSetDocumentRt.pByteFile = Share.Utils.ResampleJPG(pSetDocumentRt.pByteFile);
                    }
                    _rtn = await _client.SetDocumentAsync(pSetDocumentRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<SetDocumentWithAgentContractRp> SetDocumentWithAgentContractAsync(SetDocumentWithAgentContractRt pSetDocumentWithAgentContractRt) {
            SetDocumentWithAgentContractRp _rtn = new SetDocumentWithAgentContractRp();
            using (var _client = CreateClient()) {
                try {
                    string[] _fileExt = { "JPG", "JPEG", "PNG" };
                    if (pSetDocumentWithAgentContractRt.pDocumentModel.Any()) {
                        if (_fileExt.Contains(pSetDocumentWithAgentContractRt.pDocumentModel.FirstOrDefault().wDocExt.ToUpper()) && pSetDocumentWithAgentContractRt.bActionType == 'I')
                            pSetDocumentWithAgentContractRt.pByteFile = Share.Utils.ResampleJPG(pSetDocumentWithAgentContractRt.pByteFile);
                    }
                    _rtn = await _client.SetDocumentWithAgentContractAsync(pSetDocumentWithAgentContractRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public SetDocumentRp SetDocument(SetDocumentRt pSetDocumentRt) {
            SetDocumentRp _rtn = new SetDocumentRp();
            using (var _client = CreateClient()) {
                try {
                    string[] _fileExt = { "JPG", "JPEG", "PNG" };
                    if (pSetDocumentRt.pDocumentModel.Any()) {
                        if (_fileExt.Contains(pSetDocumentRt.pDocumentModel.FirstOrDefault().wDocExt.ToUpper()))
                            pSetDocumentRt.pByteFile = Share.Utils.ResampleJPG(pSetDocumentRt.pByteFile);
                    }
                    _rtn = _client.SetDocument(pSetDocumentRt);
                } catch (Exception) {
                    throw;
                }
            }

            return _rtn;
        }

        public async Task<GetPrintoutAlignLstRp> GetPrintoutAlignLst(GetPrintoutAlignLstRt pRt) {
            GetPrintoutAlignLstRp _rtn = new GetPrintoutAlignLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPrintoutAlignLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetAgentTreeRp> GetAgentTreeAsync(GetAgentTreeRt_Base pRt) {
            GetAgentTreeRp _rtn = new GetAgentTreeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentTreeAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<SetPrintoutAlignRp> SetPrintoutAlign(SetPrintoutAlignRt pRt) {
            SetPrintoutAlignRp _rtn = new SetPrintoutAlignRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetPrintoutAlignAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        //public async Task<string> SetProcessSMS(SetProcessSMSRt pRt) {
        //    string _rtn = string.Empty;
        //    using (var _client = CreateClient()) {
        //        try {
        //            _rtn = await _client.SetProcessSMSAsync(pRt);

        //        }
        //        catch (Exception ex) {
        //            throw ex;
        //        }
        //    }
        //    return _rtn;
        //}

        public async Task<OnlyMsgRp_Base> SetUsr(SetUsrRt pRt) {
            OnlyMsgRp_Base _rtn = new OnlyMsgRp_Base();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetUsrAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GenStaffCardActCodeRp> GenStaffCardActCode(GenStaffCardActCodeRt pRt) {
            GenStaffCardActCodeRp _rtn = new GenStaffCardActCodeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GenStaffCardActCodeAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMUserByUsrIdRp> GetMUserByUsrId(GetMUserByUsrIdRt pRt) {
            GetMUserByUsrIdRp _rtn = new GetMUserByUsrIdRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMUserByUsrIdAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetUserRp> GetUser(GetUserRt pRt) {
            GetUserRp _rtn = new GetUserRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetUserAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetUserRp GetUser_Base(GetUserRt pRt) {
            GetUserRp _rtn = new GetUserRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetUser(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetUsrSMSTel_BASERp GetUsrSMSTel_BASE(GetUsrSMSTel_BASERt pRt) {
            GetUsrSMSTel_BASERp _rtn = new GetUsrSMSTel_BASERp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetUsrSMSTel_BASE(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetUserRp> SetUser(SetUserRt pRt) {
            SetUserRp _rtn = new SetUserRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetUserAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSettlePeriodListRp> GetSettlePeriodList(GetSettlePeriodListRt pRt) {
            var _rtn = new GetSettlePeriodListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSettlePeriodListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCustomerByTelbCustIdOrRIdRp> GetCustomerByTelbCustIdOrRId(GetCustomerByTelbCustIdOrRIdRt pRt) {
            GetCustomerByTelbCustIdOrRIdRp _rtn = new GetCustomerByTelbCustIdOrRIdRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCustomerByTelbCustIdOrRIdAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetFunctionFilterRp> GetFunctionFilter(GetFunctionFilterRt pRt) {
            GetFunctionFilterRp _rtn = new GetFunctionFilterRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetFunctionFilterAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public SetFunctionFilterRp SetFunctionFilter(SetFunctionFilterRt pRt) {
            SetFunctionFilterRp _rtn = new SetFunctionFilterRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetFunctionFilter(pRt);
                } catch (Exception) {
                    throw;
                }
            }

            return _rtn;
        }

        public async Task<SetUserEnquiryLogRp> SetUserEnquiryLogAsync(SetUserEnquiryLogRt pRt) {
            SetUserEnquiryLogRp _rtn = new SetUserEnquiryLogRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetUserEnquiryLogAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetAgentRelationRp> GetAgentRelationAsync(GetAgentRelationRt pRt) {
            GetAgentRelationRp _rtn = new GetAgentRelationRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentRelationAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetAgentRelation_DisplayRp> GetAgentRelation_DisplayAsync(GetAgentRelationRt pRt) {
            GetAgentRelation_DisplayRp _rtn = new GetAgentRelation_DisplayRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentRelation_DisplayAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public SetAgentRelationRp SetAgentRelation(SetAgentRelationRt pRt) {
            SetAgentRelationRp _rtn = new SetAgentRelationRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetAgentRelation(pRt);
                } catch (Exception) {
                    throw;
                }
            }

            return _rtn;
        }

        public async Task<GetAgentLabelRp> GetAgentLabelAsync(GetAgentLabelRt pRt) {
            GetAgentLabelRp _rtn = new GetAgentLabelRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentLabelAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public GetAgentLabelRp GetAgentLabel(GetAgentLabelRt pRt) {
            GetAgentLabelRp _rtn = new GetAgentLabelRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentLabel(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public GetAgentRemarkHistoryRp GetAgentRemarkHistoryList(GetAgentRemarkHistoryRt pRt) {
            GetAgentRemarkHistoryRp _rtn = new GetAgentRemarkHistoryRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentRemarkHistoryList(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetAgentRemarkHistoryRp> GetAgentRemarkHistoryListAsync(GetAgentRemarkHistoryRt pRt) {
            GetAgentRemarkHistoryRp _rtn = new GetAgentRemarkHistoryRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentRemarkHistoryListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetFlowSetRp> GetFlowSetAsync(GetFlowSetRt pRt) {
            GetFlowSetRp _rtn = new GetFlowSetRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetFlowSetAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetDataTableRp_Base> GetFlowDataAsync(GetFlowDataRt pRt) {
            GetDataTableRp_Base _rtn = new GetDataTableRp_Base();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetFlowDataAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetDataTableRp_Base GetFlowData(GetFlowDataRt pRt) {
            GetDataTableRp_Base _rtn = new GetDataTableRp_Base();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetFlowData(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCardCodeRp> GetCardCodeAsync(GetCardCodeRt pRt) {
            GetCardCodeRp _rtn = new GetCardCodeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCardCodeAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetIOUTran_Base_ByRowIDResultRp> GetIOUTran_Base_ByRowID(long RowId) {
            GetIOUTran_Base_ByRowIDResultRp _rtn = new GetIOUTran_Base_ByRowIDResultRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetIOUTran_Base_ByRowIDAsync(new GetByRowIdRt_Base() { RowID = RowId });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetChipTran_Base_ByRowIDResultRp> GetChipTran_Base_ByRowID(long RowId) {
            GetChipTran_Base_ByRowIDResultRp _rtn = new GetChipTran_Base_ByRowIDResultRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetChipTran_Base_ByRowIDAsync(new GetByRowIdRt_Base() { RowID = RowId });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetChipTran_Base_ByGuidRp> GetChipTran_Base_ByGuid(GetChipTran_Base_ByGuidRt pRt) {
            GetChipTran_Base_ByGuidRp _rtn = new GetChipTran_Base_ByGuidRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetChipTran_Base_ByGuidAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCapitalTran_Base_ByRowIDResultRp> GetCapitalTran_Base_ByRowID(long RowId) {
            GetCapitalTran_Base_ByRowIDResultRp _rtn = new GetCapitalTran_Base_ByRowIDResultRp();

            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCapitalTran_Base_ByRowIDAsync(new GetByRowIdRt_Base() { RowID = RowId });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSpecialIOUTran_Base_ByRowIDResultRp> GetSpecialIOUTran_Base_ByRowIDAsync(long RowId) {
            GetSpecialIOUTran_Base_ByRowIDResultRp _rtn = new GetSpecialIOUTran_Base_ByRowIDResultRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSpecialIOUTran_Base_ByRowIDAsync(new GetByRowIdRt_Base() { RowID = RowId });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetSpecialIOUTran_Base_ByRowIDResultRp GetSpecialIOUTran_Base_ByRowID(long RowId) {
            GetSpecialIOUTran_Base_ByRowIDResultRp _rtn = new GetSpecialIOUTran_Base_ByRowIDResultRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetSpecialIOUTran_Base_ByRowID(new GetByRowIdRt_Base() { RowID = RowId });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetIOUTran_Base_RptAustResultRp> GetIOUTran_Base_RptAust(GetIOUTran_Base_RptAustRt pRt) {
            GetIOUTran_Base_RptAustResultRp _rtn = new GetIOUTran_Base_RptAustResultRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetIOUTran_Base_RptAustAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetIOUTran_Base_PrintDataResultRp> GetIOUTran_Base_PrintData(GetIOUTran_Base_PrintDataRt pRt) {
            GetIOUTran_Base_PrintDataResultRp _rtn = new GetIOUTran_Base_PrintDataResultRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetIOUTran_Base_PrintDataAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSpecialIOUTran_Base_PrintDataResultRp> GetSpecialIOUTran_Base_PrintData(GetIOUTran_Base_PrintDataRt pRt) {
            GetSpecialIOUTran_Base_PrintDataResultRp _rtn = new GetSpecialIOUTran_Base_PrintDataResultRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSpecialIOUTran_Base_PrintDataAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetFoodDrinkBalSummaryRp> GetFoodDrinkBalSummaryAsync(GetFoodDrinkBalSummaryRt pRt) {
            GetFoodDrinkBalSummaryRp _rtn = new GetFoodDrinkBalSummaryRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetFoodDrinkBalSummaryAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetFoodDrinkBalSummary_V2Rp> GetFoodDrinkBalSummary_V2Async(GetFoodDrinkBalSummary_V2Rt pRt) {
            GetFoodDrinkBalSummary_V2Rp _rtn = new GetFoodDrinkBalSummary_V2Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetFoodDrinkBalSummary_V2Async(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSettleTranDtlSumDeduct_BaseRp> GetSettleTranDtlSumDeduct_BaseAsync(GetSettleTranDtlSumDeduct_BaseRt pRt) {
            GetSettleTranDtlSumDeduct_BaseRp _rtn = new GetSettleTranDtlSumDeduct_BaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSettleTranDtlSumDeduct_BaseAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSettleTranDtlSumPointExpDtl_BaseRp> GetSettleTranDtlSumPointExpDtl_BaseAsync(GetSettleTranDtlSumPointExpDtl_BaseRt pRt) {
            GetSettleTranDtlSumPointExpDtl_BaseRp _rtn = new GetSettleTranDtlSumPointExpDtl_BaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSettleTranDtlSumPointExpDtl_BaseAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTransferAllTranRp> GetTransferAllTranAsync(GetByGUIDRt pRt) {
            GetTransferAllTranRp _rtn = new GetTransferAllTranRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTransferAllTranAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetTransferAllTranRp GetTransferAllTran(GetByGUIDRt pRt) {
            GetTransferAllTranRp _rtn = new GetTransferAllTranRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetTransferAllTran(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTransferAllTran_PrintRp> GetTransferAllTran_PrintAsync(GetByGUIDRt pRt) {
            GetTransferAllTran_PrintRp _rtn = new GetTransferAllTran_PrintRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTransferAllTran_PrintAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSettleTranCommSummaryRp> GetSettleTranCommSummaryAsync(GetSettleTranCommSummaryRt pRt) {
            GetSettleTranCommSummaryRp _rtn = new GetSettleTranCommSummaryRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSettleTranCommSummaryAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentPointAndCommByYearMthRp> GetAgentPointAndCommByYearMthAsync(GetAgentPointAndCommByYearMthRt pRt) {
            GetAgentPointAndCommByYearMthRp _rtn = new GetAgentPointAndCommByYearMthRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentPointAndCommByYearMthAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetTransferCentreRollBackRp SetTransferCentreRollBack(SetTransferCentreRollBackRt pRt) {
            SetTransferCentreRollBackRp _rtn = new SetTransferCentreRollBackRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetTransferCentreRollBack(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetTransferCentreRollBackRp> SetTransferCentreRollBackAsync(SetTransferCentreRollBackRt pRt) {
            SetTransferCentreRollBackRp _rtn = new SetTransferCentreRollBackRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetTransferCentreRollBackAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAccountingSummaryValuesRp> GetAccountingSummaryValues(GetAccountingSummaryValuesRt pRt) {
            GetAccountingSummaryValuesRp _rtn = new GetAccountingSummaryValuesRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAccountingSummaryValuesAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetBaseExcelExportRp> GetBaseExcelExport(string pToken) {
            GetBaseExcelExportRp _rtn = new GetBaseExcelExportRp();
            try {
                using (var _client = CreateClient()) {
                    GetBaseExcelExportRt _rt = new GetBaseExcelExportRt();
                    _rt.wReportToken = pToken;
                    _rtn = await _client.GetBaseExcelExportAsync(_rt);
                }
            } catch (Exception ex) {
                throw ex;
            }
            return _rtn;
        }

        public async Task<GenBaseAccessTokenRp> GenBaseAccessToken(string pParam) {
            GenBaseAccessTokenRp _rtn = new GenBaseAccessTokenRp();
            using (var _client = CreateClient()) {
                try {
                    GenBaseAccessTokenRt _rt = new GenBaseAccessTokenRt() { pParam = pParam, bUsrId = LoginInfo.wUserId, bIp = LoginInfo.wCurrentIp, bMainCompNo = LoginInfo.wCompMainNo };
                    _rtn = await _client.GenBaseAccessTokenAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetIOUTran_Base_GroupIOURp GetIOUTran_Base_GroupIOU(GetIOUTran_Base_GroupIOURt pRt) {
            GetIOUTran_Base_GroupIOURp _rtn = new GetIOUTran_Base_GroupIOURp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetIOUTran_Base_GroupIOU(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #region CRM

        public async Task<GetAgentAuthList_ByAgentCodeInRp> GetAgentAuthList_ByAgentCodeInAsync(GetByAgentCodeIn_Base pRt) {
            GetAgentAuthList_ByAgentCodeInRp _rtn = new GetAgentAuthList_ByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentAuthList_ByAgentCodeInAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }

            return _rtn;
        }

        public async Task<GetAgentSubLevelList_ByAgentCodeInRp> GetAgentSubLevelList_ByAgentCodeInAsync(GetByAgentCodeIn_Base pRt) {
            GetAgentSubLevelList_ByAgentCodeInRp _rtn = new GetAgentSubLevelList_ByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentSubLevelList_ByAgentCodeInAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }

            return _rtn;
        }

        public async Task<GetAgentCustomerList_ByAgentCodeInRp> GetAgentCustomerList_ByAgentCodeInAsync(GetByAgentCodeIn_Base pRt) {
            GetAgentCustomerList_ByAgentCodeInRp _rtn = new GetAgentCustomerList_ByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentCustomerList_ByAgentCodeInAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }

            return _rtn;
        }

        //public async Task<GetAgentRollRankRp> GetAgentRollRankAsync(GetAgentRollRankRt pRt) {
        //    GetAgentRollRankRp _rtn = new GetAgentRollRankRp();
        //    using (var _client = CreateClient()) {
        //        try {
        //            _rtn = await _client.GetAgentRollRankAsync(pRt);
        //        } catch (Exception) {
        //            throw;
        //        }
        //    }

        //    return _rtn;
        //}

        //public async Task<GetAgentRollingFlowRp> GetAgentRollingFlowAsync(GetAgentRollingFlowRt pRt) {
        //    GetAgentRollingFlowRp _rtn = new GetAgentRollingFlowRp();
        //    using (var _client = CreateClient()) {
        //        try {
        //            _rtn = await _client.GetAgentRollingFlowAsync(pRt);
        //        } catch (Exception) {
        //            throw;
        //        }
        //    }

        //    return _rtn;
        //}

        //public async Task<GetAgentCustWLSettleInstantRp> GetAgentCustWLSettleInstantAsync(GetAgentCustWLSettleInstantRt pRt) {
        //    GetAgentCustWLSettleInstantRp _rtn = new GetAgentCustWLSettleInstantRp();
        //    using (var _client = CreateClient()) {
        //        try {
        //            _rtn = await _client.GetAgentCustWLSettleInstantAsync(pRt);
        //        } catch (Exception) {
        //            throw;
        //        }
        //    }

        //    return _rtn;
        //}

        //public async Task<GetAgentIOURp> GetAgentIOUAsync(GetAgentIOURt pRt) {
        //    GetAgentIOURp _rtn = new GetAgentIOURp();
        //    using (var _client = CreateClient()) {
        //        try {
        //            _rtn = await _client.GetAgentIOUAsync(pRt);
        //        } catch (Exception) {
        //            throw;
        //        }
        //    }

        //    return _rtn;
        //}

        //public async Task<GetAgentCreditRp> GetAgentCreditAsync(GetAgentCreditRt pRt) {
        //    GetAgentCreditRp _rtn = new GetAgentCreditRp();
        //    using (var _client = CreateClient()) {
        //        try {
        //            _rtn = await _client.GetAgentCreditAsync(pRt);
        //        } catch (Exception) {
        //            throw;
        //        }
        //    }

        //    return _rtn;
        //}

        //public async Task<GetAgentTypeCRMDashRp> GetAgentTypeCRMDashAsync(GetAgentTypeCRMDashRt pRt) {
        //    GetAgentTypeCRMDashRp _rtn = new GetAgentTypeCRMDashRp();
        //    using (var _client = CreateClient()) {
        //        try {
        //            _rtn = await _client.GetAgentTypeCRMDashAsync(pRt);
        //        } catch (Exception) {
        //            throw;
        //        }
        //    }

        //    return _rtn;
        //}

        #endregion CRM

        #region Credit Summary

        public async Task<GetAgentSummaryCredit_UpLvl_V2Rp> GetAgentSummaryCredit_UpLvl_V2Async(GetAgentSummaryCredit_UpLvl_Dtl_V2Rt pRt) {
            GetAgentSummaryCredit_UpLvl_V2Rp _rtn = new GetAgentSummaryCredit_UpLvl_V2Rp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = await _client.GetAgentSummaryCredit_UpLvl_V2Async(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentSummaryCredit_UpLvl_V3Rp> GetAgentSummaryCredit_UpLvl_V3Async(GetAgentSummaryCredit_UpLvl_Dtl_V3Rt pRt) {
            GetAgentSummaryCredit_UpLvl_V3Rp _rtn = new GetAgentSummaryCredit_UpLvl_V3Rp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = await _client.GetAgentSummaryCredit_UpLvl_V3Async(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }


        public GetAgentSummaryCredit_UpLvl_Dtl_V2Rp GetAgentSummaryCredit_UpLvl_Dtl_V2(GetAgentSummaryCredit_UpLvl_Dtl_V2Rt pRt) {
            GetAgentSummaryCredit_UpLvl_Dtl_V2Rp _rtn = new GetAgentSummaryCredit_UpLvl_Dtl_V2Rp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetAgentSummaryCredit_UpLvl_Dtl_V2(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetAgentSummaryCredit_UpLvl_Dtl_V3Rp GetAgentSummaryCredit_UpLvl_Dtl_V3(GetAgentSummaryCredit_UpLvl_Dtl_V3Rt pRt) {
            GetAgentSummaryCredit_UpLvl_Dtl_V3Rp _rtn = new GetAgentSummaryCredit_UpLvl_Dtl_V3Rp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetAgentSummaryCredit_UpLvl_Dtl_V3(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetAgentSummaryCredit_UpLvl_Dtl_V3_HoldCommRp GetAgentSummaryCredit_UpLvl_Dtl_V3_HoldComm(GetAgentSummaryCredit_UpLvl_Dtl_V3_HoldCommRt pRt) {
            GetAgentSummaryCredit_UpLvl_Dtl_V3_HoldCommRp _rtn = new GetAgentSummaryCredit_UpLvl_Dtl_V3_HoldCommRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetAgentSummaryCredit_UpLvl_Dtl_V3_HoldComm(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetAgentSummaryCredit_Dtl_V2Rp GetAgentSummaryCredit_Dtl_V2(GetAgentSummaryCredit_UpLvl_Dtl_V2Rt pRt) {
            GetAgentSummaryCredit_Dtl_V2Rp _rtn = new GetAgentSummaryCredit_Dtl_V2Rp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetAgentSummaryCredit_Dtl_V2(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetAgentSummaryCredit_Dtl_V3Rp GetAgentSummaryCredit_Dtl_V3(GetAgentSummaryCredit_UpLvl_Dtl_V3Rt pRt) {
            GetAgentSummaryCredit_Dtl_V3Rp _rtn = new GetAgentSummaryCredit_Dtl_V3Rp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetAgentSummaryCredit_Dtl_V3(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetAgentSummaryCredit_FreezeDtlRp GetAgentSummaryCredit_FreezeDtl(GetAgentSummaryCredit_FreezeDtlRt pRt) {
            GetAgentSummaryCredit_FreezeDtlRp _rtn = new GetAgentSummaryCredit_FreezeDtlRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetAgentSummaryCredit_FreezeDtl(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetAgentSummaryCredit_IOUPenalty_V2Rp GetAgentSummaryCredit_IOUPenalty_V2(GetAgentSummaryCredit_IOUPenalty_V2Rt pRt) {
            GetAgentSummaryCredit_IOUPenalty_V2Rp _rtn = new GetAgentSummaryCredit_IOUPenalty_V2Rp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetAgentSummaryCredit_IOUPenalty_V2(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetHtmlRp> GetHtml(GetHtmlRt pRt) {
            GetHtmlRp _rtn = new GetHtmlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetHtmlAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetMthEndFxRateRp> GetMthEndFxRate(GetMthEndFxRateRt pRt) {
            GetMthEndFxRateRp _rtn = new GetMthEndFxRateRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMthEndFxRateAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetMthEndFxRateRp SetMthEndFxRate(SetMthEndFxRateRt pRt) {
            SetMthEndFxRateRp _rtn = new SetMthEndFxRateRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetMthEndFxRate(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetCentroidPersonCheckHTMLRp GetCentroidPersonCheckHTML(GetCentroidPersonCheckHTMLRt pRt) {
            GetCentroidPersonCheckHTMLRp _rtn = new GetCentroidPersonCheckHTMLRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCentroidPersonCheckHTML(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetCentroidPersonCheckHTMLRp> GetCentroidPersonCheckHTMLAsync(GetCentroidPersonCheckHTMLRt pRt) {
            GetCentroidPersonCheckHTMLRp _rtn = new GetCentroidPersonCheckHTMLRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCentroidPersonCheckHTMLAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        #endregion Credit Summary

        public async Task<GetAgentCreditLabelRp> GetAgentCreditLabelAsync(GetAgentCreditLabelRt pRt) {
            GetAgentCreditLabelRp _rtn = new GetAgentCreditLabelRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentCreditLabelAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetAgentLock_ByAgentActionRp GetAgentLock_ByAgentAction(GetAgentLock_ByAgentActionRt pRt) {
            GetAgentLock_ByAgentActionRp _rtn = new GetAgentLock_ByAgentActionRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentLock_ByAgentAction(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetDeptCommunicationListRp> GetDeptCommunicationListAsync(GetDeptCommunicationListRt pRt) {
            GetDeptCommunicationListRp _rtn = new GetDeptCommunicationListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetDeptCommunicationListAsync(pRt);
                    _rtn.wRecordCount = _rtn.wLst.Length > 0 ? _rtn.wLst[0].wCnt : 0;
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetDeptCommunicationRp> SetDeptCommunicationAsync(SetDeptCommunicationRt pRt) {
            SetDeptCommunicationRp _rtn = new SetDeptCommunicationRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetDeptCommunicationAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentAuth_UserControlRp> GetAgentAuth_UserControlAsync(GetByAgentCodeIn_Base pRt) {
            GetAgentAuth_UserControlRp _rtn = new GetAgentAuth_UserControlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentAuth_UserControlAsync(pRt);
                    _rtn.wRecordCount = _rtn.wLst.Count();
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetUser_UserControlRp> GetUser_UserControlAsync() {
            GetUser_UserControlRp _rtn = new GetUser_UserControlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetUser_UserControlAsync();
                    _rtn.wRecordCount = _rtn.wLst.Count();
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetUser_UserControlRp GetUser_UserControl() {
            GetUser_UserControlRp _rtn = new GetUser_UserControlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetUser_UserControl();
                    _rtn.wRecordCount = _rtn.wLst.Count();
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #region 查數易-->戶口過期次數&累計轉碼月份顯示

        public async Task<GetAgentSummaryCredit_OverdueCntRp> GetAgentSummaryCredit_OverdueCnt(GetAgentSummaryCredit_OverdueCntRt pRt) {
            GetAgentSummaryCredit_OverdueCntRp _rtn = new GetAgentSummaryCredit_OverdueCntRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentSummaryCredit_OverdueCntAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentSummary_RollingMonthLstRp> GetAgentSummary_RollingMonthLst(GetAgentSummary_RollingMonthLstRt pRt) {
            GetAgentSummary_RollingMonthLstRp _rtn = new GetAgentSummary_RollingMonthLstRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentSummary_RollingMonthLstAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        #region Agent Auth List
        public GetAgentAuthList_AgentCodeRp GetAgentAuthList_AgentCode(GetAgentAuthList_AgentCodeRt pRt) {
            GetAgentAuthList_AgentCodeRp _rtn = new GetAgentAuthList_AgentCodeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentAuthList_AgentCode(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetAgentAuthList_ByCNameRp GetAgentAuthList_ByCName(GetAgentAuthList_ByCNameRt pRt) {
            GetAgentAuthList_ByCNameRp _rtn = new GetAgentAuthList_ByCNameRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentAuthList_ByCName(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #endregion 查數易-->戶口過期次數&累計轉碼月份顯示

        public async Task<GetBFPointSummary_ByAgentCodeInRp> GetBFPointSummary_ByAgentCodeIn(GetBFPointSummary_ByAgentCodeInRt pRt) {
            var _rtn = new GetBFPointSummary_ByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBFPointSummary_ByAgentCodeInAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMthEndCurrListRp> GetMthEndCurrList(GetMthEndCurrListRt pRt) {
            var _rtn = new GetMthEndCurrListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMthEndCurrListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetAgentProfileRp GetAgentProfile(GetAgentCRMBarByKeyRt pRt) {
            GetAgentProfileRp _rtn = new GetAgentProfileRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentProfile(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentProfileRp> GetAgentProfileAsync(GetAgentCRMBarByKeyRt pRt) {
            GetAgentProfileRp _rtn = new GetAgentProfileRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentProfileAsync(pRt);
                } catch (Exception ex) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentFollowRp> GetAgentFollowAsync(GetAgentCRMBarByKeyRt pRt) {
            GetAgentFollowRp _rtn = new GetAgentFollowRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentFollowAsync(pRt);
                } catch (Exception ex) {
                    throw;
                }
            }
            return _rtn;
        }


        public async Task<GetAgentFollow_LeaderRp> GetAgentFollow_LeaderAsync(GetAgentCRMBarByKeyRt pRt) {
            GetAgentFollow_LeaderRp _rtn = new GetAgentFollow_LeaderRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentFollow_LeaderAsync(pRt);
                } catch (Exception ex) {
                    throw;
                }
            }
            return _rtn;
        }


        public async Task<GetAgentType_tagsRp> GetAgentType_tagsAsync(GetAgentCRMBarByKeyRt pRt) {
            GetAgentType_tagsRp _rtn = new GetAgentType_tagsRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentType_tagsAsync(pRt);
                } catch (Exception ex) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentPerformanceRp> GetAgentPerformanceAsync(GetAgentCRMBarByKeyRt pRt) {
            GetAgentPerformanceRp _rtn = new GetAgentPerformanceRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentPerformanceAsync(pRt);
                } catch (Exception ex) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentPerformance_RollingRp> GetAgentPerformance_RollingAsync(GetAgentCRMBarByKeyRt pRt) {
            GetAgentPerformance_RollingRp _rtn = new GetAgentPerformance_RollingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentPerformance_RollingAsync(pRt);
                } catch (Exception ex) {
                    throw;
                }
            }
            return _rtn;
        }



        public async Task<GetAgentCredit_SUNCRMRp> GetAgentCredit_SUNCRMAsync(GetAgentCRMBarByKeyRt pRt) {
            GetAgentCredit_SUNCRMRp _rtn = new GetAgentCredit_SUNCRMRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentCredit_SUNCRMAsync(pRt);
                } catch (Exception ex) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentCredit_tagsRp> GetAgentCredit_tagsAsync(GetAgentCRMBarByKeyRt pRt) {
            GetAgentCredit_tagsRp _rtn = new GetAgentCredit_tagsRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentCredit_tagsAsync(pRt);
                } catch (Exception ex) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentCheckInRp> GetAgentCheckInAsync(GetAgentCRMBarByKeyRt pRt) {
            GetAgentCheckInRp _rtn = new GetAgentCheckInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentCheckInAsync(pRt);
                } catch (Exception ex) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentCheckIn_tagsRp> GetAgentCheckIn_tagsAsync(GetAgentCRMBarByKeyRt pRt) {
            GetAgentCheckIn_tagsRp _rtn = new GetAgentCheckIn_tagsRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentCheckIn_tagsAsync(pRt);
                } catch (Exception ex) {
                    throw;
                }
            }
            return _rtn;
        }
        public GetExpTranCard_ByRowIDRp GetExpTranCard_ByRowId(long RowID) {
            GetExpTranCard_ByRowIDRp _rtn = new GetExpTranCard_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetExpTranCard_ByRowId(new GetByRowIdRt_Base() { RowID = RowID, bUsrId = LoginInfo.wUserId, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentGamingProductsRp> GetAgentGamingProductsAsync(GetAgentCRMBarByKeyRt pRt) {
            GetAgentGamingProductsRp _rtn = new GetAgentGamingProductsRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentGamingProductsAsync(pRt);
                } catch (Exception ex) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentWinLossDtlRp> GetAgentWinLossDtlAsync(GetAgentCRMBarByKeyRt pRt) {
            GetAgentWinLossDtlRp _rtn = new GetAgentWinLossDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentWinLossDtlAsync(pRt);
                } catch (Exception ex) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentExpensesRp> GetAgentExpensesAsync(GetAgentCRMBarByKeyRt pRt) {
            GetAgentExpensesRp _rtn = new GetAgentExpensesRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentExpensesAsync(pRt);
                } catch (Exception ex) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentLastActivityRp> GetAgentLastActivityAsync(GetAgentCRMBarByKeyRt pRt) {
            GetAgentLastActivityRp _rtn = new GetAgentLastActivityRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentLastActivityAsync(pRt);
                } catch (Exception ex) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentCheckinActivitiesRp> GetAgentCheckinActivitiesAsync(GetAgentCRMBarByKeyRt pRt) {
            GetAgentCheckinActivitiesRp _rtn = new GetAgentCheckinActivitiesRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentCheckinActivitiesAsync(pRt);
                } catch (Exception ex) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentCheckinActivitiesDtlRp> GetAgentCheckinActivitiesDtlAsync(GetAgentCRMBarByKeyRt pRt) {
            GetAgentCheckinActivitiesDtlRp _rtn = new GetAgentCheckinActivitiesDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentCheckinActivitiesDtlAsync(pRt);
                } catch (Exception ex) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentFavoriteVIPHotelRp> GetAgentFavoriteVIPHotelAsync(GetAgentCRMBarByKeyRt pRt) {
            GetAgentFavoriteVIPHotelRp _rtn = new GetAgentFavoriteVIPHotelRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentFavoriteVIPHotelAsync(pRt);
                } catch (Exception ex) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentTreeViewRp> GetAgentTreeViewAsync(GetAgentCRMBarByKeyRt pRt) {
            GetAgentTreeViewRp _rtn = new GetAgentTreeViewRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentTreeViewAsync(pRt);
                } catch (Exception ex) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentScheduleRp> GetAgentScheduleAsync(GetAgentCRMBarByKeyRt pRt) {
            GetAgentScheduleRp _rtn = new GetAgentScheduleRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentScheduleAsync(pRt);
                } catch (Exception ex) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentCommentRp> GetAgentCommentAsync(GetAgentCRMBarByKeyRt pRt) {
            GetAgentCommentRp _rtn = new GetAgentCommentRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentCommentAsync(pRt);
                } catch (Exception ex) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentMeetUpRp> GetAgentMeetUpAsync(GetAgentCRMBarByKeyRt pRt) {
            GetAgentMeetUpRp _rtn = new GetAgentMeetUpRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentMeetUpAsync(pRt);
                } catch (Exception ex) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentMeetUpDtlRp> GetAgentMeetUpDtlAsync(GetAgentCRMBarByKeyRt pRt) {
            GetAgentMeetUpDtlRp _rtn = new GetAgentMeetUpDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentMeetUpDtlAsync(pRt);
                } catch (Exception ex) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentMeetUpV2Rp> GetAgentMeetUpV2Async(GetAgentCRMBarByKeyRt pRt) {
            GetAgentMeetUpV2Rp _rtn = new GetAgentMeetUpV2Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentMeetUpV2Async(pRt);
                } catch (Exception ex) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentPreferenceAndInterestRp> GetAgentPreferenceAndInterestAsync(GetAgentCRMBarByKeyRt pRt) {
            GetAgentPreferenceAndInterestRp _rtn = new GetAgentPreferenceAndInterestRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentPreferenceAndInterestAsync(pRt);
                } catch (Exception ex) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentShoppingRecordRp> GetAgentShoppingRecordAsync(GetAgentCRMBarByKeyRt pRt) {
            GetAgentShoppingRecordRp _rtn = new GetAgentShoppingRecordRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentShoppingRecordAsync(pRt);
                } catch (Exception ex) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<BenefitToListRp> GetAgentBenefitToListAsync(GetAgentCRMBarByKeyRt pRt) {
            BenefitToListRp _rtn = new BenefitToListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentBenefitToListAsync(pRt);
                } catch (Exception ex) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentPreferenceAndInterestV2_MasterRp> GetAgentPreferenceAndInterestV2_MasterAsync() {
            GetAgentPreferenceAndInterestV2_MasterRp _rtn = new GetAgentPreferenceAndInterestV2_MasterRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentPreferenceAndInterestV2_MasterAsync();
                } catch (Exception ex) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetAgentPreferenceAndInterestV2_MasterRp GetAgentPreferenceAndInterestV2_Master() {
            GetAgentPreferenceAndInterestV2_MasterRp _rtn = new GetAgentPreferenceAndInterestV2_MasterRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentPreferenceAndInterestV2_Master();
                } catch (Exception ex) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentPreferenceAndInterestV2_DetailsRp> GetAgentPreferenceAndInterestV2_DetailsAsync(GetAgentCRMBarByKeyRt pRt) {
            GetAgentPreferenceAndInterestV2_DetailsRp _rtn = new GetAgentPreferenceAndInterestV2_DetailsRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentPreferenceAndInterestV2_DetailsAsync(pRt);
                } catch (Exception ex) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetAgentPreferenceAndInterestV2_DetailsRp GetAgentPreferenceAndInterestV2_Details(GetAgentCRMBarByKeyRt pRt) {
            GetAgentPreferenceAndInterestV2_DetailsRp _rtn = new GetAgentPreferenceAndInterestV2_DetailsRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentPreferenceAndInterestV2_Details(pRt);
                } catch (Exception ex) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetAgentReferrerUCRp GetAgentReferrerUC(GetAgentReferrerUCRt pRt) {
            GetAgentReferrerUCRp _rtn = new GetAgentReferrerUCRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentReferrerUC(pRt);
                } catch (Exception ex) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentReferrerUCRp> GetAgentReferrerUCAsync(GetAgentReferrerUCRt pRt) {
            GetAgentReferrerUCRp _rtn = new GetAgentReferrerUCRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentReferrerUCAsync(pRt);
                } catch (Exception ex) {
                    throw;
                }
            }
            return _rtn;
        }


        public async Task<OnlyMsgRp_Base> PostIpad3BoAsync(PostIpad3BORt pRt) {
            OnlyMsgRp_Base _rtn = new OnlyMsgRp_Base();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.PostIpad3BOAsync(pRt);
                } catch (Exception ex) {
                    throw;
                }
            }
            return _rtn;
        }


        public async Task<GetAgentLabelMDRp> GetAgentLabelMDAsync(GetAgentLabelMDRt pRt) {
            GetAgentLabelMDRp _rtn = new GetAgentLabelMDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentLabel_MDAsync(pRt);
                } catch (Exception ex) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetNameCardRp> GetNameCardAsync(GetNameCardRt pRt) {
            GetNameCardRp _rtn = new GetNameCardRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetNameCardAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetNameCardLstRp> GetNameCardLstAsync(GetNameCardLstRt pRt) {
            GetNameCardLstRp _rtn = new GetNameCardLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetNameCardLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetNameCardRp> SetNameCardAsync(SetNameCardRt pRt) {
            SetNameCardRp _rtn = new SetNameCardRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetNameCardAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetIVRSuccessRp> GetIVRSuccessAsync(GetIVRSuccessRt pRt) {
            GetIVRSuccessRp _rtn = new GetIVRSuccessRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetIVRSuccessAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetIVRSuccessRp> SetIVRSuccessAsync(SetIVRSuccessRt pRt) {
            SetIVRSuccessRp _rtn = new SetIVRSuccessRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetIVRSuccessAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCustomerRemarkRp> GetCustomerRemarkAsync(GetCustomerRemarkRt pRt) {
            GetCustomerRemarkRp _rtn = new GetCustomerRemarkRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCustomerRemarkAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentIdentityLstRp> GetAgentIdentityLst(GetAgentIdentityLstRt pRt) {
            GetAgentIdentityLstRp _rtn = new GetAgentIdentityLstRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentIdentityLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetAgentSummaryPhotoRp> GetAgentSummaryPhoto(GetAgentSummaryPhotoRt pRt) {
            GetAgentSummaryPhotoRp _rtn = new GetAgentSummaryPhotoRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentSummaryPhotoAsync(pRt);
                    if (_rtn.wLst != null) {
                        byte[][] _wByteFileLst = new byte[_rtn.wLst.Count()][];
                        int i = 0;
                        foreach (GetAgentSummaryPhotoResult wResult in _rtn.wLst) {
                            Binary bin = wResult.wFileData;
                            _wByteFileLst[i] = bin.ToArray();
                            i++;
                        }
                        _rtn.wByteFileLst = _wByteFileLst;
                    }
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetCalendarInfoByDateRp> GetCalendarInfoByDate(GetCalendarInfoByDateRt pRt) {
            GetCalendarInfoByDateRp _rtn = new GetCalendarInfoByDateRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCalendarInfoByDateAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetCalendarInfoListRp> GetCalendarInfoList(GetCalendarInfoListRt pRt) {
            GetCalendarInfoListRp _rtn = new GetCalendarInfoListRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCalendarInfoListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetCalendarInfoRp> GetCalendarInfo(GetCalendarInfoRt pRt) {
            GetCalendarInfoRp _rtn = new GetCalendarInfoRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCalendarInfoAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<OnlyMsgRp_Base> SetCalendarInfo(SetCalendarInfoRt pRt) {
            OnlyMsgRp_Base _rtn = new OnlyMsgRp_Base();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetCalendarInfoAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public GetFunctionSearchPanelRp GetFunctionSearchPanel(GetFunctionSearchPanelRt pRt) {
            GetFunctionSearchPanelRp _rtn = new GetFunctionSearchPanelRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetFunctionSearchPanel(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetMD_AgentDataAnalysis_BaseRp> GetMD_AgentDataAnalysis_Base(GetMD_AgentDataAnalysis_BaseRt pRt) {
            GetMD_AgentDataAnalysis_BaseRp _rtn = new GetMD_AgentDataAnalysis_BaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMD_AgentDataAnalysis_BaseAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<string> GetAgentMobileStatus(string apiName, string pAgentCodeIn) {
            string _result = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _result = await _client.GetAgentMobileStatusAsync(apiName, pAgentCodeIn);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _result;
        }

        public async Task<GetMDAgentList_MDDRp> GetMDAgentList_MDD(GetMDAgentSearchRt pRt) {
            GetMDAgentList_MDDRp _rp = new GetMDAgentList_MDDRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetMDAgentList_MDDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetMDAgentNewAssignList_MDDRp> GetMDAgentNewAssignList_MDD(GetMDAgentSearchRt pRt) {
            GetMDAgentNewAssignList_MDDRp _rp = new GetMDAgentNewAssignList_MDDRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetMDAgentNewAssignList_MDDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetMDAgentTransferList_MDDRp> GetMDAgentTransferList_MDD(GetMDAgentSearchRt pRt) {
            GetMDAgentTransferList_MDDRp _rp = new GetMDAgentTransferList_MDDRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetMDAgentTransferList_MDDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetAgentTripListByRollInTimeRp> GetAgentTripListByRollInTime(GetAgentTripListByRollInTimeRt pRt) {
            GetAgentTripListByRollInTimeRp _rp = new GetAgentTripListByRollInTimeRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetAgentTripListByRollInTimeAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetMDAgentTripList_MonthSchedule_MDDRp> GetMDAgentTripList_MonthSchedule_MDD(GetMDAgentTripList_MonthSchedule_MDDRt pRt) {
            GetMDAgentTripList_MonthSchedule_MDDRp _rp = new GetMDAgentTripList_MonthSchedule_MDDRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetMDAgentTripList_MonthSchedule_MDDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetMDAgentTripList_Month_MDDRp> GetMDAgentTripList_Month_MDD(GetMDAgentTripList_Month_MDDRt pRt) {
            GetMDAgentTripList_Month_MDDRp _rp = new GetMDAgentTripList_Month_MDDRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetMDAgentTripList_Month_MDDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetTeamMemberList_MDDRp> GetTeamMemberList_MDD(GetTeamMemberList_MDDRt pRt) {
            GetTeamMemberList_MDDRp _rp = new GetTeamMemberList_MDDRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetTeamMemberList_MDDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetMDAgentTripDtlList_Month_MDDRp> GetMDAgentTripDtlList_Month_MDD(GetMDAgentTripDtlList_Month_MDDRt pRt) {
            GetMDAgentTripDtlList_Month_MDDRp _rp = new GetMDAgentTripDtlList_Month_MDDRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetMDAgentTripDtlList_Month_MDDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetDocumentLstByRefRIDRp> GetDocumentLstByRefRID(GetDocumentLstByRefRIDRt pRt) {
            GetDocumentLstByRefRIDRp _rp = new GetDocumentLstByRefRIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetDocumentLstByRefRIDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }


        public async Task<GetMDTeamAnalysisRp> GetMDTeamAnalysis(GetMDTeamAnalysisRt pRt) {
            GetMDTeamAnalysisRp _rp = new GetMDTeamAnalysisRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetMDTeamAnalysisAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetMDTeamContactRp> GetMDTeamContact(GetMDTeamContactRt pRt) {
            GetMDTeamContactRp _rp = new GetMDTeamContactRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetMDTeamContactAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetMDBossPhoto_ByAgentCodeInRp> GetMDBossPhoto_ByAgentCodeIn(GetMDBossPhoto_ByAgentCodeInRt pRt) {
            GetMDBossPhoto_ByAgentCodeInRp _rtn = new GetMDBossPhoto_ByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMDBossPhoto_ByAgentCodeInAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }


        public GetCheckIVRRp GetCheckIVR(GetCheckIVRRt pRt) {
            GetCheckIVRRp _rtn = new GetCheckIVRRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCheckIVR(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<SUNCRM_GetAgentScheduleByDateRp> SUNCRM_GetAgentScheduleByDate(SUNCRM_GetAgentScheduleByDateRt pRt) {
            SUNCRM_GetAgentScheduleByDateRp _rtn = new SUNCRM_GetAgentScheduleByDateRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SUNCRM_GetAgentScheduleByDateAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SUNCRM_GetAgentActivityDateRp> SUNCRM_GetAgentActivityDateAsync(SUNCRM_GetAgentActivityDateRt pRt) {
            SUNCRM_GetAgentActivityDateRp _rtn = new SUNCRM_GetAgentActivityDateRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SUNCRM_GetAgentActivityDateAsync(pRt);
                } catch (Exception ex) {
                    throw;
                }
            }
            return _rtn;
        }
        public async Task<GetDocumentByGuidRp> GetDocumentByGuidAsync(GetDocumentByGuidRt pRt) {
            GetDocumentByGuidRp _rtn = new GetDocumentByGuidRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetDocumentByGuidAsync(pRt);
                } catch (Exception ex) {
                    throw;
                }
            }
            return _rtn;
        }


        public async Task<GetDocumentByGuidRp> GetDocumentByGuidSUNERPAsync(GetDocumentByGuidRt pRt) {
            GetDocumentByGuidRp _rtn = new GetDocumentByGuidRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetDocumentByGuidSUNERPAsync(pRt);
                } catch (Exception ex) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetMDAgentList_MDD_V2Rp> GetMDAgentList_MDD_V2(GetMDAgentSearchRt pRt) {
            GetMDAgentList_MDD_V2Rp _rp = new GetMDAgentList_MDD_V2Rp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetMDAgentList_MDD_V2Async(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetFollowTeamMember_ByAgentCodeInRp> GetFollowTeamMember_ByAgentCodeIn(GetFollowTeamMember_ByAgentCodeInRt pRt) {
            GetFollowTeamMember_ByAgentCodeInRp _rtn = new GetFollowTeamMember_ByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetFollowTeamMember_ByAgentCodeInAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetIOUDialRp> GetIOUDialAsync(GetByRowIdRt_Base pRt) {
            GetIOUDialRp _rtn = new GetIOUDialRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetIOUDialAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetIOUDialDtlRp> GetIOUDialDtlAsync(GetByRowIdRt_Base pRt) {
            GetIOUDialDtlRp _rtn = new GetIOUDialDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetIOUDialDtlAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetIOUDialRp> SetIOUDialAsync(SetIOUDialRt pRt) {
            SetIOUDialRp _rtn = new SetIOUDialRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetIOUDialAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }

            return _rtn;
        }

        public async Task<GetMD_AgentDataAnalysis_V2_Manage_MeetingRp> GetMD_AgentDataAnalysis_V2_Manage_MeetingAsync(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_Manage_MeetingRp _rtn = new GetMD_AgentDataAnalysis_V2_Manage_MeetingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMD_AgentDataAnalysis_V2_Manage_MeetingAsync(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMD_AgentDataAnalysis_V2_Manage_DinnerRp> GetMD_AgentDataAnalysis_V2_Manage_DinnerAsync(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_Manage_DinnerRp _rtn = new GetMD_AgentDataAnalysis_V2_Manage_DinnerRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMD_AgentDataAnalysis_V2_Manage_DinnerAsync(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentPointExp_V2Rp> GetAgentPointExp_V2Async(GetAgentPointExp_V2Rt rt) {
            GetAgentPointExp_V2Rp _rtn = new GetAgentPointExp_V2Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentPointExp_V2Async(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetRollComboRp GetRollCombo(GetRollComboRt pRt) {
            GetRollComboRp _rtn = new GetRollComboRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetRollCombo(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetUsrSMSTel_ByAgentCodeInRp> GetUsrSMSTel_ByAgentCodeInAsync(GetUsrSMSRt pRt) {
            GetUsrSMSTel_ByAgentCodeInRp _rtn = new GetUsrSMSTel_ByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetUsrSMSTel_ByAgentCodeInAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetSMSTemplateByTemplatePrefixRp GetSMSTemplateByTemplatePrefix(GetSMSTemplateByTemplatePrefixRt pRt) {
            GetSMSTemplateByTemplatePrefixRp _rtn = new GetSMSTemplateByTemplatePrefixRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetSMSTemplateByTemplatePrefix(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;

        }


        public GetAgentAuthTelByAgentCodeInRp GetAgentAuthTelByAgentCodeIn(GetAgentAuthTelByAgentCodeInRt pRt) {
            GetAgentAuthTelByAgentCodeInRp _rtn = new GetAgentAuthTelByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentAuthTelByAgentCodeIn(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;

        }


        public GetSMSLang_ByAgentCodeInRp GetSMSLang_ByAgentCodeIn(GetSMSLang_ByAgentCodeInRt pRt) {
            GetSMSLang_ByAgentCodeInRp _rtn = new GetSMSLang_ByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetSMSLang_ByAgentCodeIn(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;

        }



        public GetSMSHistoryBySMSTypeRp GetSMSHistoryBySMSType(GetSMSHistoryBySMSTypeRt pRt) {
            GetSMSHistoryBySMSTypeRp _rtn = new GetSMSHistoryBySMSTypeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetSMSHistoryBySMSType(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetApiGoogleTranslateRp> SetApiGoogleTranslate(SetApiGoogleTranslateRt pRt) {
            SetApiGoogleTranslateRp _rtn = new SetApiGoogleTranslateRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetApiGoogleTranslateAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetPreviewPrintOutInfoRp GetPreviewPrintOutInfo(GetPreviewPrintOutInfoRt pRt) {
            GetPreviewPrintOutInfoRp _rtn = new GetPreviewPrintOutInfoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPreviewPrintOutInfo(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentSuggestCompAmountRp> GetSuggestCompAmountAsync(GetSuggestCompAmountRt pRt) {
            GetAgentSuggestCompAmountRp _rtn = new GetAgentSuggestCompAmountRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSuggestCompAmountAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<CallModifyBenefitsRp> CallModifyBenefitsAsync(CallModifyBenefitsRt pRt) {
            CallModifyBenefitsRp _rtn = new CallModifyBenefitsRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.CallModifyBenefitsAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCapitalTran_FreezeSourceRp> GetCapitalTran_FreezeSourceAsync(GetCapitalTran_FreezeSourceRt pRt) {
            GetCapitalTran_FreezeSourceRp _rtn = new GetCapitalTran_FreezeSourceRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCapitalTran_FreezeSourceAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetBPlayTranDtl_BaseRp> GetBPlayTranDtl_BaseAsync(GetBPlayTranDtl_BaseRt pRt) {
            GetBPlayTranDtl_BaseRp _rtn = new GetBPlayTranDtl_BaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBPlayTranDtl_BaseAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public GetUsrSMSTel_CountTelRp GetUsrSMSTel_CountTel(GetUsrSMSTel_CountTelRt pRt) {
            GetUsrSMSTel_CountTelRp _rtn = new GetUsrSMSTel_CountTelRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetUsrSMSTel_CountTel(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetUsrSMSTel_CountTelRp> GetUsrSMSTel_CountTelAsync(GetUsrSMSTel_CountTelRt pRt) {
            GetUsrSMSTel_CountTelRp _rtn = new GetUsrSMSTel_CountTelRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetUsrSMSTel_CountTelAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        #region "SUNERP"
        public async Task<GetDocumentByCategoryDocTypeRp> GetDocumentByCategoryDocTypeAsync(GetDocumentByCategoryDocTypeRt pRt) {
            GetDocumentByCategoryDocTypeRp _rtn = new GetDocumentByCategoryDocTypeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetDocumentByCategoryDocTypeAsync(pRt);
                    if (_rtn.wLst != null) {
                        byte[][] _wByteFileLst = new byte[_rtn.wLst.Count()][];
                        int i = 0;
                        foreach (GetDocumentByCategoryDocTypeResult wResult in _rtn.wLst) {
                            Binary bin = wResult.FileData;
                            _wByteFileLst[i] = bin.ToArray();
                            wResult.FileDataByte = bin.ToArray();
                            i++;
                        }
                        _rtn.wByteFileLst = _wByteFileLst;
                    }
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public GetDocumentByCategoryDocTypeRp GetDocumentByCategoryDocType(GetDocumentByCategoryDocTypeRt pRt) {
            GetDocumentByCategoryDocTypeRp _rtn = new GetDocumentByCategoryDocTypeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetDocumentByCategoryDocType(pRt);
                    if (_rtn.wLst != null) {
                        byte[][] _wByteFileLst = new byte[_rtn.wLst.Count()][];
                        int i = 0;
                        foreach (GetDocumentByCategoryDocTypeResult wResult in _rtn.wLst) {
                            Binary bin = wResult.FileData;
                            _wByteFileLst[i] = bin.ToArray();
                            wResult.FileDataByte = bin.ToArray();
                            i++;
                        }
                        _rtn.wByteFileLst = _wByteFileLst;
                    }
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;

        }

        public async Task<GetDocumentByCategoryTypeRp> GetDocumentByCategoryTypeSUNERPAsync(GetDocumentByCategoryTypeRt pGetDocumentByCategoryTypeRt) {
            GetDocumentByCategoryTypeRp _rtn = new GetDocumentByCategoryTypeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetDocumentByCategoryTypeSUNERPAsync(pGetDocumentByCategoryTypeRt);
                    if (_rtn.wLst != null) {
                        byte[][] _wByteFileLst = new byte[_rtn.wLst.Count()][];
                        int i = 0;
                        foreach (GetDocumentByCategoryTypeResult wResult in _rtn.wLst) {
                            Binary bin = wResult.wFileData;
                            _wByteFileLst[i] = bin.ToArray();
                            wResult.wFileDataByte = bin.ToArray();
                            i++;
                        }
                        _rtn.wByteFileLst = _wByteFileLst;
                    }
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public GetDocumentByCategoryTypeRp GetDocumentByCategoryTypeSUNERP(GetDocumentByCategoryTypeRt pGetDocumentByCategoryTypeRt) {
            GetDocumentByCategoryTypeRp _rtn = new GetDocumentByCategoryTypeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetDocumentByCategoryTypeSUNERP(pGetDocumentByCategoryTypeRt);
                    if (_rtn.wLst != null) {
                        byte[][] _wByteFileLst = new byte[_rtn.wLst.Count()][];
                        int i = 0;
                        foreach (GetDocumentByCategoryTypeResult wResult in _rtn.wLst) {
                            Binary bin = wResult.wFileData;
                            _wByteFileLst[i] = bin.ToArray();
                            wResult.wFileDataByte = bin.ToArray();
                            i++;
                        }
                        _rtn.wByteFileLst = _wByteFileLst;
                    }
                } catch (Exception) {
                    throw;
                }
            }

            return _rtn;
        }

        public async Task<SetDocumentRp> SetDocumentSUNERPAsync(SetDocumentRt pSetDocumentRt) {
            SetDocumentRp _rtn = new SetDocumentRp();
            using (var _client = CreateClient()) {
                try {
                    string[] _fileExt = { "JPG", "JPEG", "PNG" };
                    if (pSetDocumentRt.pDocumentModel.Any()) {
                        if (_fileExt.Contains(pSetDocumentRt.pDocumentModel.FirstOrDefault().wDocExt.ToUpper()) && pSetDocumentRt.bActionType == 'I')
                            pSetDocumentRt.pByteFile = Share.Utils.ResampleJPG(pSetDocumentRt.pByteFile);
                    }
                    _rtn = await _client.SetDocumentSUNERPAsync(pSetDocumentRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public SetDocumentRp SetDocumentSUNERP(SetDocumentRt pSetDocumentRt) {
            SetDocumentRp _rtn = new SetDocumentRp();
            using (var _client = CreateClient()) {
                try {
                    string[] _fileExt = { "JPG", "JPEG", "PNG" };
                    if (pSetDocumentRt.pDocumentModel.Any()) {
                        if (_fileExt.Contains(pSetDocumentRt.pDocumentModel.FirstOrDefault().wDocExt.ToUpper()))
                            pSetDocumentRt.pByteFile = Share.Utils.ResampleJPG(pSetDocumentRt.pByteFile);
                    }
                    _rtn = _client.SetDocumentSUNERP(pSetDocumentRt);
                } catch (Exception) {
                    throw;
                }
            }

            return _rtn;
        }

        public GetLookUpItemListByTypesRp GetLookUpItemListByTypes(GetLookUpItemListByTypesRt pRt) {
            using (var _client = CreateClient()) {
                try {
                    return _client.GetLookUpItemListByTypes(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }
        }

        public async Task<GetAgentBenefitsLstRp> GetAgentBenefitsLst(GetAgentBenefitsLstRt pRt) {
            GetAgentBenefitsLstRp _rtn = new GetAgentBenefitsLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentBenefitsLstAsync(pRt);
                } catch (Exception ex) {
                    throw;
                }
            }
            return _rtn;
        }


        public GetBlackListInfoByMatchKeyV2Rp GetBlackListInfoByMatchKeyV2(GetBlackListInfoByMatchKeyV2Rt pRt) {
            GetBlackListInfoByMatchKeyV2Rp _rtn = new GetBlackListInfoByMatchKeyV2Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetBlackListInfoByMatchKeyV2(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetBlackListInfoByMatchKeyV2Rp> GetBlackListInfoByMatchKeyV2Async(GetBlackListInfoByMatchKeyV2Rt pRt) {
            GetBlackListInfoByMatchKeyV2Rp _rtn = new GetBlackListInfoByMatchKeyV2Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBlackListInfoByMatchKeyV2Async(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentRelatedOutstandingRp> GetAgentRelatedOutstandingAsync(GetAgentRelatedOutstandingRt pRt) {
            GetAgentRelatedOutstandingRp _rtn = new GetAgentRelatedOutstandingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentRelatedOutstandingAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRecentPitTranDataRp> GetRecentPitTranDataAsync(GetRecentPitTranDataRt pRt) {
            GetRecentPitTranDataRp _rtn = new GetRecentPitTranDataRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRecentPitTranDataAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public GetSMSAgentOutstandingRp GetSMSAgentOutstanding(GetSMSAgentOutstandingRt pRt) {
            GetSMSAgentOutstandingRp _rtn = new GetSMSAgentOutstandingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetSMSAgentOutstanding(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSMSAgentOutstandingRp> GetSMSAgentOutstandingAsync(GetSMSAgentOutstandingRt pRt) {
            GetSMSAgentOutstandingRp _rtn = new GetSMSAgentOutstandingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSMSAgentOutstandingAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSMSAgentCreditLabelRp> GetSMSAgentCreditLabelAsync(GetByAgentCodeIn_Base pRt) {
            GetSMSAgentCreditLabelRp _rtn = new GetSMSAgentCreditLabelRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSMSAgentCreditLabelAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public GetSMSAgentCreditLabelRp GetSMSAgentCreditLabel(GetByAgentCodeIn_Base pRt) {
            GetSMSAgentCreditLabelRp _rtn = new GetSMSAgentCreditLabelRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetSMSAgentCreditLabel(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public string GetIsSkipAgentRelatedOutstandingAuthRight(long pUserRid, string pViewModelCode) {
            string _result = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _result = _client.GetIsSkipAgentRelatedOutstandingAuthRight(pUserRid, pViewModelCode);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _result;
        }
        #endregion

        #region "SUNERP Warehouse"
        public async Task<SUNCRM_GetAgentCalendarRp> SUNCRM_GetAgentCalendarAsync(SUNCRM_GetAgentCalendarRt pRt) {
            using (var _client = CreateClient()) {
                try {
                    return await _client.SUNCRM_GetAgentCalendarAsync(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }
        }

        public SUNCRM_GetAgentActivityListRp SUNCRM_GetAgentActivityList(SUNCRM_GetAgentActivityListRt pRt) {
            using (var _client = CreateClient()) {
                try {
                    return _client.SUNCRM_GetAgentActivityList(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }
        }

        public SUNCRM_GetAgentActivityCountRp SUNCRM_GetAgentActivityCount(SUNCRM_GetAgentActivityCountRt pRt) {
            using (var _client = CreateClient()) {
                try {
                    return _client.SUNCRM_GetAgentActivityCount(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }
        }
        #endregion
    }

}
