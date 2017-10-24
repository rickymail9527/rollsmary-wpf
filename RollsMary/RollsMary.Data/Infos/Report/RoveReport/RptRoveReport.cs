using iTextSharp.text;
using iTextSharp.text.pdf;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.RequestModels.Report;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.IO;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 戶口->巨額報表管理
    /// RptRoveReport
    /// </summary>
    public class RptRoveReport : BaseActiveReport, IActiveReport {


        private string P_InputStream;

        public RptRoveReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();

        }

        public byte[] ExportPDFReport() {
            bool export = true;

            P_InputStream = __currDirectory;

            if (__valCollect["pRowID"] is string) pRowID = Convert.ToInt64(__valCollect["pRowID"]);
            if (__valCollect["pCompNo"] is string) pCompNo = Convert.ToInt32(__valCollect["pCompNo"]);
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();

            switch (pCompNo) {

                case 21:
                case 24:
                case 10:
                case 20:
                case 17:
                case 29:
                    //21 銀河1,  24 銀河2, 10星際,20 星際(營運)(+ 17 星際3f)
                    //P_InputStream = __currDirectory + "PDFTemplate\\Rove_CEG.pdf";
                    P_InputStream = __currDirectory + "PDFTemplate\\Rove_CEG_v2.pdf";
                    //return GetPDF_CEG();
                    return GetPDF_CEG_v2();

                case 50:
                case 28:
                case 80:
                case 23:
                    //50 威尼斯, 28 金沙城,  23 四季, 80 金沙,
                    return GetPDF_SVP();

                case 70:
                case 22:
                case 60:
                case 18:
                case 61:
                    //70 永利2, 22 永利鉅星 (+60	永利1 ,18	永利3)
                    return GetPDF_Wynn();

                case 16:
                case 19:
                    //16 MGM, 19 MGM33,
                    return GetPDF_MGM();

                case 90:
                case 27:
                case 36:
                case 37:
                    //90 新濠, 27 新濠30 
                    return GetPDF_COD();

                case 15:
                case 40:
                case 25:
                case 26:
                    //15 蘭桂坊, 40 新葡京, 26 25 凱旋門1 & 21 
                    return GetPDF_SJM();

                default:
                    return EmptyPDFDocument;
            }
        }

        //21 銀河1,  24 銀河2, 10星際,20 星際(營運)(+ 17 星際3f)
        //private byte[] GetPDF_CEG() {
        //    string _pMsg = string.Empty;
        //    string _pMsgDtl = string.Empty;
        //    PdfReader reader = new PdfReader(P_InputStream);
        //    using (var ms = new MemoryStream()) {
        //        using (PdfStamper stamper = new PdfStamper(reader, ms, '\0', false)) {
        //            AcroFields fields = stamper.AcroFields;
        //            try {
        //                ReportInfo _info = new ReportInfo();
        //                GetRoveListResult _rove = _info.GetRoveList(new GetRoveListRt { pAgentCodeIn = string.Empty, pCompNo = 0, pCountry = string.Empty, pCustCName = string.Empty, pFDate = null, pTDate = null, pIsBlacklist = ' ', pSourceOfFund = string.Empty, pRowID = pRowID, pLineGrp = pLineGrp }, ref _pMsg).FirstOrDefault();
        //                if (_pMsg.Equals("OK") && _rove != null && _rove.wRecordCount > 0) {
        //                    List<GetRoveDtlListResult> _roveDtl = _info.GetRoveDtlList(new GetRoveDtlListRt { pTranNo = _rove.wTranNo }, ref _pMsgDtl);

        //                    fields.SetField("003drpDD", _rove.wDate.ToString("dd"));
        //                    fields.SetField("002drpMM", _rove.wDate.ToString("MM"));
        //                    fields.SetField("001txtY", _rove.wDate.ToString("yyyy"));

        //                    //Property 所屬娛樂場 (唔肯定)                        
        //                    fields.SetField("02drpP", _rove.wCompName);
        //                    //fields.SetField("02drpP", "GGM");

        //                    //Promoter Room Name 貴賓廳 (唔肯定)
        //                    fields.SetField("03drpPRN", _rove.wRoomName);
        //                    //fields.SetField("03drpPRN", "PR027");

        //                    //Membership No 會員編號
        //                    fields.SetField("04txtMN", _rove.wMembershipNo);

        //                    //Collaborator 合作人姓名
        //                    fields.SetField("05txtCN", _rove.wIsSamePerson.Equals('Y') ? string.Empty : _rove.wAgentCName);

        //                    //Collarborator ID No. 合作人身份證明文件號碼
        //                    fields.SetField("06txtCIN", _rove.wIsSamePerson.Equals('Y') ? string.Empty : _rove.wAgentIDNo);

        //                    //Family Name 姓氏
        //                    fields.SetField("07txtFN", _rove.wCustLastName);

        //                    //Given Names 名字
        //                    fields.SetField("08txtGN", _rove.wCustFirstName);

        //                    //Gender 性別
        //                    fields.SetField("09rdG", _rove.wGender.ToString());

        //                    //Chinese Name 中文姓名
        //                    fields.SetField("10txtCN", _rove.wCustCName);

        //                    //Date of Birth 出生日期
        //                    fields.SetField("11cdrpDD", _rove.wBirthDate == null ? string.Empty : Convert.ToDateTime(_rove.wBirthDate).ToString("dd"));
        //                    fields.SetField("11bdrpMM", _rove.wBirthDate == null ? string.Empty : Convert.ToDateTime(_rove.wBirthDate).ToString("MM"));
        //                    fields.SetField("11atxtY", _rove.wBirthDate == null ? string.Empty : Convert.ToDateTime(_rove.wBirthDate).ToString("yyyy"));

        //                    //Identification 身份証明文件
        //                    fields.SetField("12drpID", _rove.wCustIDType);

        //                    //Place of Birth 出生地點
        //                    fields.SetField("13drpPOB", _rove.wBirthPlace);

        //                    //Identification Issued In 身份証明文件發出地點
        //                    fields.SetField("14drpIII", _rove.wCustIDNationality);

        //                    //Identification No. 身份証明文件號碼
        //                    fields.SetField("15txtIN", _rove.wCustIDNo);

        //                    //Occupation (Please define business nature) 職業 (請說明業務性質)
        //                    fields.SetField("16txtOccupation", _rove.wOccupation);

        //                    //Country/Location 國家/地區
        //                    fields.SetField("17drpCountry", _rove.wCountry);

        //                    //Address
        //                    fields.SetField("17txtStreet", _rove.wAddress);

        //                    //Source Of Fund 資金來源
        //                    fields.SetField("18aPersonal_Income", _rove.wSourceOfFund.Contains("INCOME") ? "Yes" : string.Empty);
        //                    fields.SetField("18bBusiness_profit", _rove.wSourceOfFund.Contains("PROFIT") ? "Yes" : string.Empty);
        //                    fields.SetField("18cMarker_IOU", _rove.wSourceOfFund.Contains("IOU") ? "Yes" : string.Empty);
        //                    fields.SetField("18dSavings", _rove.wSourceOfFund.Contains("SAVING") ? "Yes" : string.Empty);
        //                    fields.SetField("18eOther", _rove.wSourceOfFund.Contains("OTHER") ? "Yes" : string.Empty);
        //                    fields.SetField("18txt", _rove.wOtherSourceOfFund);

        //                    fields.SetField("20txtComments", _rove.wRemark);
        //                    fields.SetField("21txtPreparedBy", _rove.wUpdByName);
        //                    fields.SetField("22txtStaffID", _rove.wStaffNo);

        //                    SetQRCode(fields, stamper, 1, "P1", "Barcode2");
        //                    SetQRCode(fields, stamper, 2, GenQRCode_bcP1(_rove), "bcP1");
        //                    SetQRCode(fields, stamper, 2, GenQRCode_bcP3(_rove), "bcP3");

        //                    int count = 0;
        //                    for (int i = 0; i < _roveDtl.GroupBy(x => x.wTranType).Select(x => x.First()).Count(); i++) {
        //                        string _tranType = _roveDtl.GroupBy(x => x.wTranType).ToList()[i].Key;
        //                        List<GetRoveDtlListResult> _roveDtlLst = _roveDtl.Where(x => x.wTranType.Equals(_tranType)).ToList();
        //                        string _section = Convert.ToChar(Convert.ToInt32('a') + i).ToString();
        //                        fields.SetField(string.Concat("19", _section, "01drpTC"), _tranType);
        //                        fields.SetField(string.Concat("19", _section, "03drpCurrency"), "HKD");
        //                        fields.SetField(string.Concat("19", _section, "04txtAmount"), _roveDtlLst.Sum(x => x.wAmount).ToString("0"));

        //                        for (int j = 0; j < _roveDtlLst.Count; j++) {
        //                            fields.SetField(string.Concat("19", _section, (j + 1).ToString(), "1TT"), _roveDtlLst[j].wTenderType);
        //                            fields.SetField(string.Concat("19", _section, (j + 1).ToString(), "2Amount"), _roveDtlLst[j].wAmount.ToString());
        //                            fields.SetField(string.Concat("19", _section, (j + 1).ToString(), "3BC"), _roveDtlLst[j].wBankConc.ToString());
        //                            fields.SetField(string.Concat("19", _section, (j + 1).ToString(), "4Reference"), _roveDtlLst[j].wTicketRefNo);
        //                            fields.SetField(string.Concat("19", _section, (j + 1).ToString(), "5NPRR"), _roveDtlLst[j].wRelName);
        //                            fields.SetField(string.Concat("19", _section, (j + 1).ToString(), "6FT"), _roveDtlLst[j].wFundTransfer.Equals('Y') ? "1" : "true");
        //                        }

        //                        SetQRCode(fields, stamper, 2, GenQRCode_bcP2(_roveDtlLst, i), "bcP20" + (i + 1).ToString());
        //                        count++;
        //                    }
        //                    for (int i = 5; i > _roveDtl.GroupBy(x => x.wTranType).Select(x => x.First()).Count() - 1; i--) {
        //                        SetQRCode(fields, stamper, 2, GenQRCode_bcP2(null, i), "bcP20" + (i + 1).ToString());
        //                    }








        //                    stamper.FormFlattening = false;
        //                    fields.GenerateAppearances = false;
        //                    stamper.Close();


        //                }
        //                stamper.Close();
        //                reader.Close();
        //                return ms.ToArray();
        //            } catch (Exception ex) {
        //                throw ex;
        //            }
        //        }
        //    }
        //}

        private byte[] GetPDF_CEG_v2() {
            string _pMsg = string.Empty;
            string _pMsgDtl = string.Empty;
            string _pMsgID = string.Empty;
            int _additionalPageStartIdx = 5;
            PdfReader reader = new PdfReader(P_InputStream);
            using (var ms = new MemoryStream()) {
                using (PdfStamper stamper = new PdfStamper(reader, ms, '\0', false)) {
                    AcroFields fields = stamper.AcroFields;
                    try {
                        ReportInfo _info = new ReportInfo();
                        GetRoveListResult _rove = _info.GetRoveList(new GetRoveListRt { pAgentCodeIn = string.Empty, pCompNo = 0, pCountry = string.Empty, pCustCName = string.Empty, pFDate = null, pTDate = null, pIsBlacklist = ' ', pSourceOfFund = string.Empty, pRowID = pRowID, pLineGrp = pLineGrp }, ref _pMsg).FirstOrDefault();
                        if (_pMsg.Equals("OK") && _rove != null && _rove.wRecordCount > 0) {
                            GetRoveDtlListResult _roveDtl = _info.GetRoveDtlList(new GetRoveDtlListRt { pTranNo = _rove.wTranNo }, ref _pMsgDtl).FirstOrDefault();
                            List<GetRoveIdentity_ByTranNoWithDocResult> _roveIdentity = _info.GetRoveIdentity_ByTranNoWithDoc(new GetRoveIdentity_ByTranNoRt { pTranNo = _rove.wTranNo }, ref _pMsgID);

                            GetRoveIdentity_ByTranNoWithDocResult _agent = _roveIdentity.Where(m => m.wType == "AGENT").FirstOrDefault();
                            GetRoveIdentity_ByTranNoWithDocResult _player = _roveIdentity.Where(m => m.wType == "PLAYER").FirstOrDefault();

                            GetRoveIdentity_ByTranNoWithDocResult _guest = _rove.wHasThirdParty == 'Y' ? _player : _agent;
                            GetRoveIdentity_ByTranNoWithDocResult _owner = _rove.wHasThirdParty == 'Y' ? _agent : null;

                            #region Part 1a
                            fields.SetField("01txtTD", _rove.wDate.ToString("dd/MM/yyyy"));

                            //    //Property 所屬娛樂場 (唔肯定)                        
                            //    fields.SetField("02drpP", _rove.wCompName);
                            //    //fields.SetField("02drpP", "GGM");

                            //    //Promoter Room Name 貴賓廳 (唔肯定)
                            //    fields.SetField("03drpPRN", _rove.wRoomName);
                            //    //fields.SetField("03drpPRN", "PR027");

                            ////Collaborator 合作人姓名
                            //fields.SetField("05txtColl", _rove.wHasThirdParty.Equals('Y') ? _owner.wCName : string.Empty);
                            ////Collarborator ID No. 合作人身份證明文件號碼
                            //fields.SetField("06txtCID", _rove.wHasThirdParty.Equals('Y') ? _owner.wIDNo : string.Empty);
                            //Family Name 姓氏
                            fields.SetField("07txtFN", _guest.wELastName);
                            //Given Names 名字
                            fields.SetField("08txtGN", _guest.wEFirstName);
                            //Chinese Name 中文姓名
                            fields.SetField("09txtCN", _guest.wCName);
                            //Date of Birth(DD/ MM/YYYY)出生日期
                            fields.SetField("10txtDOB", _guest.wBirthDate != null ? ((DateTime)_guest.wBirthDate).ToString("dd/MM/yyyy") : string.Empty);
                            //Gender 性別
                            fields.SetField("11drpG", _guest.wGender.ToString());
                            //Place of Birth 出生地點
                            fields.SetField("12drpPOB", _guest.wBirthPlace);
                            //Nationality 國籍
                            fields.SetField("13drpN", _guest.wNationality);
                            //Identification 身份証明文件
                            fields.SetField("14drpID", ConvertIDType_CEG(_guest.wIDType, _guest.wIDIssuePlace));
                            //Identification No. 身份証明文件號碼
                            fields.SetField("15txtIN", _guest.wIDNo);
                            //Identification Issued In 身份証明文件發出地點
                            fields.SetField("16drpIII", _guest.wIDIssuePlace);
                            //Occupation (Please define business nature)職業 (請說明業務性質)
                            fields.SetField("17txtOcc", _guest.wOccupation);
                            //GEG Membership No 會員編號 (If applicable 如適用)
                            fields.SetField("18txtMN", _guest.wMembershipNo);
                            //Country/Location 國家／地區
                            fields.SetField("19drpCountry", _guest.wCountry);
                            //City, Street, Building, Floor & Flat 城市，街名，大廈名稱，樓數及座號
                            var _guestAdd = new string[] { _guest.wProvince, _guest.wCity, _guest.wStreet, _guest.wDoorNo, _guest.wBuilding, _guest.wFloor, _guest.wFlat };
                            fields.SetField("19txtStreet", string.Join(" ", _guestAdd.Where(s => !string.IsNullOrWhiteSpace(s))));

                            #region Source Of Fund
                            //薪金
                            fields.SetField("20aPersonal_Income", _rove.wSourceOfFund.Contains("INCOME") ? "Yes" : string.Empty);
                            //企業盈利
                            fields.SetField("20bBusiness_profit", _rove.wSourceOfFund.Contains("PROFIT") ? "Yes" : string.Empty);
                            //借貸
                            fields.SetField("20cMarker/IOU", _rove.wSourceOfFund.Contains("IOU") ? "Yes" : string.Empty);
                            //儲蓄
                            fields.SetField("20dSavings", _rove.wSourceOfFund.Contains("SAVING") ? "Yes" : string.Empty);
                            //其他
                            fields.SetField("20eOther", _rove.wSourceOfFund.Contains("OTHER") ? "Yes" : string.Empty);
                            //(請註明)
                            fields.SetField("20txt", "");
                            #endregion

                            #endregion

                            #region Part 1b
                            if (_rove.wHasThirdParty.Equals('Y') && _owner != null) {
                                //Family Name 姓氏
                                fields.SetField("BO01atxtFN", _owner.wELastName);
                                //Given Names 名字
                                fields.SetField("BO02atxtGN", _owner.wEFirstName);
                                //Chinese Name 中文姓名
                                fields.SetField("BO03atxtCN", _owner.wCName);
                                //Date of Birth(DD/ MM/YYYY)出生日期
                                fields.SetField("BO04atxtDOB", _owner.wBirthDate != null ? ((DateTime)_owner.wBirthDate).ToString("dd/MM/yyyy") : string.Empty);
                                //Gender 性別
                                fields.SetField("BO05adrpG", _owner.wGender.ToString());
                                //Place of Birth 出生地點
                                fields.SetField("BO06adrpPOB", _owner.wBirthPlace);
                                //Nationality 國籍
                                fields.SetField("BO07adrpN", _owner.wNationality);
                                //Identification 身份証明文件
                                fields.SetField("BO08adrpID", ConvertIDType_CEG(_owner.wIDType, _owner.wIDIssuePlace));
                                //Identification No. 身份証明文件號碼
                                fields.SetField("BO09atxtIN", _owner.wIDNo);
                                //Identification Issued In 身份証明文件發出地點
                                fields.SetField("BO10adrpIII", _owner.wIDIssuePlace);
                                //Occupation (Please define business nature)職業 (請說明業務性質)
                                fields.SetField("BO11atxtOcc", _owner.wOccupation);
                                //Role 交易中的角色
                                fields.SetField("BO12adrpRole", "001");
                                //Description of Party Disclosed 此角色人物在交易中的描述
                                fields.SetField("BO13atxtDPD", "A/C by which rolling is compiled");
                                //Country/Location 國家／地區
                                fields.SetField("BO14atxtComp", "");
                                //City, Street, Building, Floor & Flat 城市，街名，大廈名稱，樓數及座號
                                var _ownerAdd = new string[] { _owner.wProvince, _owner.wCity, _owner.wStreet, _owner.wDoorNo, _owner.wBuilding, _owner.wFloor, _owner.wFlat };
                                fields.SetField("BO15atxtAdd", string.Join(" ", _ownerAdd.Where(s => !string.IsNullOrWhiteSpace(s))));
                            }
                            #endregion

                            #region Transaction
                            //Transaction Code 交易碼
                            fields.SetField("21TC01drpTC", _roveDtl.wTranType);
                            //Payment Methods 資金種類
                            fields.SetField("21a01drpPM", _roveDtl.wTenderType);
                            //Reference # 票據號碼
                            fields.SetField("21a02Ref", _roveDtl.wTicketRefNo);
                            //Amount 金額 (HKD)
                            fields.SetField("21a03Amount", _roveDtl.wAmountHKD.ToString());
                            //Bank/Concessionaires 銀行名稱／其他館之籌碼
                            fields.SetField("21a04drpBC", _roveDtl.wBankConc);
                            //Name of Payer/ Recipient/Remitter 付款人／收款人／匯款人姓名
                            fields.SetField("21a05NPRR", _roveDtl.wRelName);
                            //XBR 跨境交易
                            fields.SetField("21a06drpXBR", _roveDtl.wXBR == 'Y' ? "1" : "0");
                            //Orig. Country 原國家
                            fields.SetField("21a07drpOrgCtry", _roveDtl.wCountry);
                            //Orig. Ccy 原幣別
                            fields.SetField("21a08drpOrgCcy", _roveDtl.wCurrCode);
                            //Rate 匯率
                            fields.SetField("21a09txtRate", _roveDtl.wFxRate.ToString());
                            //Orig. Amt 原金額
                            fields.SetField("21a10txtOrgAmt", _roveDtl.wAmount.ToString());
                            //Trans. Remarks 交易備註
                            fields.SetField("21a11txtRemarks", _roveDtl.wRemark);
                            #endregion

                            //Comments 註解
                            fields.SetField("22txtComments", _rove.wRemark);
                            //This report is prepared by 報告書製作人員姓名
                            fields.SetField("23txtPreparedBy", _rove.wUpdByName);
                            //Staff ID 職員號碼
                            fields.SetField("24txtStaffID", _rove.wStaffNo); //ToDo

                            //Page 1 QRCode
                            var bcP1 = GenQRCode_bcP1(fields);
                            var BO01 = GenQRCode_BO(fields, 'a');
                            var BO02 = GenQRCode_BO(fields, 'b');
                            var BO03 = GenQRCode_BO(fields, 'c');
                            var Barcode2 = "P1";

                            //Page 2 QRCode
                            var TR01 = GenQRCode_TR(fields, "21", 76, 109);
                            var TR02 = GenQRCode_TR(fields, "22", 110, 143);
                            var TR03 = GenQRCode_TR(fields, "23", 144, 146); // Comment, Prepared User, Staff ID

                            //Page S1 QRCode
                            var TR04 = GenQRCode_TR(fields, "31", 150, 183);
                            var TR05 = GenQRCode_TR(fields, "32", 184, 217);

                            //Page S2 QRCode
                            var TR06 = GenQRCode_TR(fields, "41", 220, 253);
                            var TR07 = GenQRCode_TR(fields, "42", 254, 287);

                            SetQRCode(fields, stamper, 1, bcP1, "bcP1");
                            SetQRCode(fields, stamper, 1, BO01, "BO01");
                            SetQRCode(fields, stamper, 1, BO02, "BO02");
                            SetQRCode(fields, stamper, 1, BO03, "BO03");
                            SetQRCode(fields, stamper, 1, Barcode2, "Barcode2");

                            SetQRCode(fields, stamper, 2, TR01, "TR01");
                            SetQRCode(fields, stamper, 2, TR02, "TR02");
                            SetQRCode(fields, stamper, 2, TR03, "TR03");

                            SetQRCode(fields, stamper, 3, TR04, "TR04");
                            SetQRCode(fields, stamper, 3, TR05, "TR05");

                            SetQRCode(fields, stamper, 4, TR06, "TR06");
                            SetQRCode(fields, stamper, 4, TR07, "TR07");

                            stamper.FormFlattening = false;
                            fields.GenerateAppearances = false;

                            if (_guest.wIDDoc != null && _guest.wIDDoc.Length > 0) {

                                SetDocImage(_additionalPageStartIdx++, stamper, reader, _guest.wIDDoc.ToArray());

                            }

                            if (_guest.wPPDoc != null && _guest.wPPDoc.Length > 0) {
                                SetDocImage(_additionalPageStartIdx++, stamper, reader, _guest.wPPDoc.ToArray());
                            }

                            if (_rove.wHasThirdParty.Equals('Y') && _owner != null) {

                                if (_owner.wIDDoc != null && _owner.wIDDoc.Length > 0) {
                                    SetDocImage(_additionalPageStartIdx++, stamper, reader, _owner.wIDDoc.ToArray());
                                }

                                if (_owner.wPPDoc != null && _owner.wPPDoc.Length > 0) {
                                    SetDocImage(_additionalPageStartIdx++, stamper, reader, _owner.wPPDoc.ToArray());
                                }
                            }


                        }
                        stamper.Close();
                        reader.Close();
                        return ms.ToArray();
                    } catch (Exception ex) {
                        throw ex;
                    }
                }
            }
        }

        private void SetDocImage(int page, PdfStamper stamper, PdfReader reader, byte[] _img) {
            var pageSize = reader.GetPageSize(1);
            stamper.InsertPage(page, pageSize);

            Image pic = Image.GetInstance(_img);

            //pic.ScaleToFit(pageSize);

            if (pic.Height > pic.Width) {
                //Maximum height is 800 pixels.
                float percentage = 0.0f;
                percentage = (pageSize.Height - 36f - 36f) / pic.Height;
                pic.ScalePercent(percentage * 100);
            } else {
                //Maximum width is 600 pixels.
                float percentage = 0.0f;
                percentage = (pageSize.Width - 36f - 36f) / pic.Width;
                pic.ScalePercent(percentage * 100);
            }

            pic.SetAbsolutePosition(36f, (pageSize.Height - pic.ScaledHeight - 36f));
            //pic.SetAbsolutePosition(0, 0);

            PdfContentByte pdfContentByte = stamper.GetOverContent(page);
            pdfContentByte.AddImage(pic, false);
        }

        #region CEG
        public Image GetQRCodeImage(string str) {
            //Create an encoder that supports outputting a BOM
            System.Text.Encoding enc = new System.Text.UTF8Encoding(true, true);

            //Get the BOM
            byte[] bom = enc.GetPreamble();

            //Get the raw bytes for the string
            byte[] bytes = enc.GetBytes(str);

            //Combine the byte arrays
            byte[] final = new byte[bom.Length + bytes.Length];
            System.Buffer.BlockCopy(bom, 0, final, 0, bom.Length);
            System.Buffer.BlockCopy(bytes, 0, final, bom.Length, bytes.Length);

            //Create are barcode using our new constructor
            var q = new BarcodeQRCode(final, 100, 100, null);

            return q.GetImage();
        }

        private void SetQRCode(AcroFields fields, PdfStamper stamper, int pageNum, string code, string fieldName) {
            var barcodeField = fields.GetFieldItem(fieldName);
            if (barcodeField != null) {


                //Get Original QR Code Size and Position
                AcroFields.FieldPosition barCodeRect = fields.GetFieldPositions(fieldName).FirstOrDefault();
                float left = barCodeRect.position.Left;
                float right = barCodeRect.position.Right;
                float top = barCodeRect.position.Top;
                float bottom = barCodeRect.position.Bottom;
                float width = right - left;
                float height = top - bottom;

                //Remove the Original QR Code in the template to make sure the new one won't be covered
                fields.RemoveField(fieldName);


                Image qrcodeImage = GetQRCodeImage(code.Trim());
                qrcodeImage.ScaleAbsolute(width, height);
                qrcodeImage.SetAbsolutePosition(left, bottom);

                PdfContentByte pdfContentByte = stamper.GetOverContent(pageNum);
                pdfContentByte.AddImage(qrcodeImage, false);
            }
        }



        private string GenQRCode_bcP1(GetRoveListResult pRove) {
            string _rtn = "";
            string _splitStr = "||";



            //_rtn = "J1" + pRove.wDate.ToString("yyyy") + _splitStr +
            //    pRove.wDate.ToString("MM").TrimStart('0') + _splitStr +
            //    pRove.wDate.ToString("dd").TrimStart('0') + _splitStr +
            //    "GGM" + _splitStr +
            //    "PR027" + _splitStr + _splitStr +
            //    pRove.wAgentCName + _splitStr +
            //    pRove.wAgentIDNo + _splitStr +
            //    pRove.wCustLastName + _splitStr +
            //    pRove.wCustFirstName + _splitStr +
            //    pRove.wGender.ToString() + _splitStr +
            //    pRove.wCustCName + _splitStr +
            //    (pRove.wBirthDate == null ? string.Empty : Convert.ToDateTime(pRove.wBirthDate).ToString("yyyy") + _splitStr) +
            //    (pRove.wBirthDate == null ? string.Empty : Convert.ToDateTime(pRove.wBirthDate).ToString("MM") + _splitStr) +
            //    (pRove.wBirthDate == null ? string.Empty : Convert.ToDateTime(pRove.wBirthDate).ToString("dd") + _splitStr) +
            //    pRove.wCustIDType + _splitStr +
            //    pRove.wBirthPlace + _splitStr +
            //    pRove.wCustIDNationality + _splitStr +
            //    pRove.wCustIDNo + _splitStr +
            //    pRove.wOccupation + _splitStr +
            //    pRove.wCountry;
            return _rtn;
        }

        private string GenQRCode_bcP1(AcroFields fields) {
            string _rtn = "J1";
            string _splitStr = "||";

            foreach (var f in fields.Fields) {
                var key = f.Key;
                var val = fields.GetField(key);

                switch (key) {
                    case "20aPersonal_Income":
                        _rtn += val == "Yes" ? "Personal_Income" : string.Empty;
                        break;
                    case "20bBusiness_profit":
                        _rtn += val == "Yes" ? "Business_profit" : string.Empty;
                        break;
                    case "20cMarker/IOU":
                        _rtn += val == "Yes" ? "Marker/IOU" : string.Empty;
                        break;
                    case "20dSavings":
                        _rtn += val == "Yes" ? "Savings" : string.Empty;
                        break;
                    case "20eOther":
                        _rtn += val == "Yes" ? "Other" : string.Empty;
                        break;
                    default:
                        _rtn += val;
                        break;
                }

                // Set Fields readonly
                fields.SetFieldProperty(key, "setfflags", PdfFormField.FF_READ_ONLY, null);

                if (key == "20txt")
                    break;
                else
                    _rtn += _splitStr;
            }

            return _rtn;
        }

        private string GenQRCode_BO(AcroFields fields, char wSeqNo) {
            string _rtn = ((char.ToUpper(wSeqNo) - 64) + 10).ToString();
            string _splitStr = "||";

            int startIdx = 26 + ((char.ToUpper(wSeqNo) - 64) - 1) * 15;

            var keys = fields.Fields.Keys.ToArray();

            for (var _i = startIdx; _i < (startIdx + 15); _i++) {
                var key = keys[_i];
                var val = fields.GetField(key);

                _rtn += val;

                // Set Fields readonly
                fields.SetFieldProperty(key, "setfflags", PdfFormField.FF_READ_ONLY, null);

                if (_i != startIdx + 14)
                    _rtn += _splitStr;
            }

            return _rtn;
        }

        private string GenQRCode_TR(AcroFields fields, string areaCode, int startIdx, int endIdx) {
            string _rtn = areaCode;
            string _splitStr = "||";

            var keys = fields.Fields.Keys.ToArray();

            for (var _i = startIdx; _i <= endIdx; _i++) {
                var key = keys[_i];
                var val = fields.GetField(key);

                _rtn += val;

                // Set Fields readonly
                fields.SetFieldProperty(key, "setfflags", PdfFormField.FF_READ_ONLY, null);

                if (_i != endIdx)
                    _rtn += _splitStr;
            }

            return _rtn;
        }

        private string GenQRCode_bcP2(List<GetRoveDtlListResult> pRoveDtlList, int i) {
            string _splitStr = "||";
            string _rtn = string.Concat("2", (i + 1).ToString(), pRoveDtlList != null && pRoveDtlList.Count > 0 ? pRoveDtlList.FirstOrDefault().wTranType ?? " " : " ", "||HKD||",
                pRoveDtlList != null && pRoveDtlList.Count > 0 ? pRoveDtlList.Sum(x => x.wAmount).ToString("0") : "0");
            //if (pRoveDtlList != null)
            //    foreach (GetRoveDtlListResult r in pRoveDtlList) {
            //        _rtn += string.Concat(_splitStr, string.IsNullOrEmpty(r.wTenderType) ? " " : r.wTenderType, _splitStr, r.wAmount == 0 ? "" : r.wAmount.ToString("0"), _splitStr, string.IsNullOrEmpty(r.wBankConc) ? " " : r.wBankConc, _splitStr,
            //            r.wTicketRefNo, _splitStr, r.wRelName, _splitStr, r.wFundTransfer.Equals('Y') ? "1" : "true");
            //    }
            //for (int j = 0; j < 6 - (pRoveDtlList != null ? pRoveDtlList.Count : 0); j++) {
            //    _rtn += "|| |||| ||||||true";
            //}
            return _rtn;

        }
        private string GenQRCode_bcP3(GetRoveListResult pRove) {
            string _rtn = "";
            string _splitStr = "||";
            //_rtn = "3" + pRove.wAddress + _splitStr +
            //    (pRove.wSourceOfFund.Contains("INCOME") ? "Personal_Income" : "") + _splitStr +
            //    (pRove.wSourceOfFund.Contains("PROFIT") ? "Business_profit" : "") + _splitStr +
            //    (pRove.wSourceOfFund.Contains("IOU") ? "Marker_IOU" : "") + _splitStr +
            //    (pRove.wSourceOfFund.Contains("SAVING") ? "Savings" : "") + _splitStr +
            //    (pRove.wSourceOfFund.Contains("OTHER") ? "Other" : "") + _splitStr +
            //    pRove.wOtherSourceOfFund + _splitStr +
            //    pRove.wRemark + _splitStr +
            //    pRove.wUpdByName + _splitStr +
            //    pRove.wStaffNo;
            return _rtn;
        }

        private string ConvertIDType_CEG(string wIDType, string wIDIssuePlace) {
            string _rtn = " ";

            switch (wIDType) {
                case "MOID":
                    _rtn = "1";
                    break;
                case "HKID":
                    _rtn = "2";
                    break;
                case "CNID":
                    _rtn = "3";
                    break;
                case "PASSPORT":
                    _rtn = "4";
                    break;
                case "PERMIT":
                case "VISA":
                    _rtn = "5";
                    break;
                case "OTHERS":
                    _rtn = "6";
                    break;
                case "ID":
                    if (wIDIssuePlace == "MAC")
                        _rtn = "1";
                    else if (wIDIssuePlace == "HKD")
                        _rtn = "2";
                    else if (wIDIssuePlace == "CHN")
                        _rtn = "3";
                    else
                        _rtn = "6";
                    break;
            }

            return _rtn;
        }
        #endregion

        // For development use Only
        private string GetAllFieldsKeyJson(AcroFields fields) {
            List<PDFField> _pdfFields = new List<PDFField>();

            foreach (var f in fields.Fields) {
                var field = new PDFField();

                var key = f.Key;
                var val = f.Value;
                var type = fields.GetFieldType(key);

                field.Key = key;
                field.Type = type.ToString();
                field.SelectOptions = new List<Option>();

                var ListOptionDisplay = new string[] { };
                var ListOptionExport = new string[] { };

                if (type == AcroFields.FIELD_TYPE_COMBO) {
                    ListOptionDisplay = fields.GetListOptionDisplay(key);
                    ListOptionExport = fields.GetListOptionExport(key);

                    for (var _i = 0; _i < ListOptionExport.Count(); _i++) {
                        field.SelectOptions.Add(new Option { Key = ListOptionExport[_i], Title = ListOptionDisplay[_i] });
                    }
                }

                _pdfFields.Add(field);
            }

            var json = Newtonsoft.Json.JsonConvert.SerializeObject(_pdfFields);

            return json;
        }

        private byte[] GetPDF_COD() {
            return new ExRoveCODReport(__valCollect).ExportExcelReport();
        }
        private byte[] GetPDF_Wynn() {
            return new ExRoveReport(__valCollect).ExportExcelReport();
        }
        private byte[] GetPDF_MGM() {
            return EmptyPDFDocument;
        }
        private byte[] GetPDF_SVP() {
            return new ExRoveReport(__valCollect).ExportExcelReport();
        }
        private byte[] GetPDF_SJM() {
            return EmptyPDFDocument;
        }
    }

    public class PDFField {
        public string Key { get; set; }
        public string Value { get; set; }
        public string Type { get; set; }
        public List<Option> SelectOptions { get; set; }
    }
}