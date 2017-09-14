using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.OptionLst;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Data.Linq;
using System.IO;
using System.Linq;

namespace RollsMary.Data.Infos.Report {
    public class ExRoveReport : BaseExcelReport, IExcelReport {
        public ExRoveReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            long pRowID;
            pRowID = Convert.ToInt64(__valCollect["pRowID"]);
            //pRowID = 10000000023062;
            long pUpdateUserRid = Convert.ToInt64(__valCollect["pUpdateUserRid"]);
            string _templatePath = __currDirectory + "ExcelTemplate\\RptRoveReport.xlsx";



            try {
                ReportInfo rptInfo = new ReportInfo();
                List<GetRoveIdentityResult> RoveIdentityLst = rptInfo.GetRoveIdentity(pRowID, pUpdateUserRid);

                GetRoveTranResult RoveTranLst = rptInfo.GetRoveTran(pRowID);
                GetRoveTranDtlResult RoveTranDtlLst = rptInfo.GetRoveTranDtl(pRowID);



                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                //ExcelWorksheet _wsChk = __excel.Worksheets[2];

                _ws.Cells["B1"].Value = "Wynn Macau Junkets ROVE Report 永利澳門賭廳巨額交易報告書";

                //1. Participants
                _ws.Cells["B5"].Value = "太陽城貴賓會";
                _ws.Cells["M5"].Value = "E281";
                _ws.Cells["X5"].Value = RoveTranLst.wReportNo;

                //2. Identification of Guest
                GetRoveIdentityResult RoveIdentity = new GetRoveIdentityResult();
                //string _wType = RoveIdentityLst.Where(x => x.wType.Equals("PLAYER")).Count() > 0 ? "PLAYER" : "AGENT";
                string _wType = RoveTranLst.wHasThirdParty == 'Y' ? "PLAYER" : "AGENT";

                RoveIdentity = RoveIdentityLst.Where(x => x.wType.Equals(_wType)).FirstOrDefault();
                _ws.Cells["F8"].Value = RoveIdentity.wCName;
                _ws.Cells["Y8"].Value = RoveIdentity.wMembershipNo;

                //Type of ID
                //switch (GuestRoveIdentity.wType) {
                //    case "MOID":
                //        _wsChk.Cells["B2"].Value = true;
                //        break;
                //    case "HKID":
                //        _wsChk.Cells["B3"].Value = true;
                //        break;
                //    case "CNID":
                //        _wsChk.Cells["B4"].Value = true;
                //        break;
                //    case "PASSPORT":
                //        _wsChk.Cells["B5"].Value = true;
                //        break;
                //    case "PERMIT":
                //        _wsChk.Cells["B6"].Value = true;
                //        break;
                //    case "OTHERS":
                //        _wsChk.Cells["B7"].Value = true;

                //        break;
                //}

                //if (RoveIdentity.wDocRowIdID == null) {
                //    __excel.Worksheets[1].Delete();
                //}

                if (RoveIdentity.wIDType == "ID") {
                    bool isMAC = false;
                    bool isHKG = false;
                    bool isCHN = false;
                    bool isOther = false;
                    switch (RoveIdentity.wIDIssuePlace) {
                        case "MAC":
                            isMAC = true;
                            break;
                        case "HKG":
                            isHKG = true;
                            break;
                        case "CHN":
                            isCHN = true;
                            break;
                        default:
                            isOther = true;
                            _ws.Cells["AB9"].Value = RoveIdentity.wOtherIDType;
                            break;
                    }

                    AddCheckBoxImg(_ws, isMAC, 6, 8, false);
                    AddCheckBoxImg(_ws, isHKG, 10, 8, false);
                    AddCheckBoxImg(_ws, isCHN, 14, 8, false);
                    AddCheckBoxImg(_ws, (RoveIdentity.wIDType == "PASSPORT"), 17, 8, false);
                    AddCheckBoxImg(_ws, (RoveIdentity.wIDType == "PERMIT"), 21, 8, false);
                    AddCheckBoxImg(_ws, isOther, 24, 8, false);

                } else {

                    AddCheckBoxImg(_ws, (RoveIdentity.wIDType == "MOID"), 6, 8, false);
                    AddCheckBoxImg(_ws, (RoveIdentity.wIDType == "HKID"), 10, 8, false);
                    AddCheckBoxImg(_ws, (RoveIdentity.wIDType == "CNID"), 14, 8, false);
                    AddCheckBoxImg(_ws, (RoveIdentity.wIDType == "PASSPORT"), 17, 8, false);
                    AddCheckBoxImg(_ws, (RoveIdentity.wIDType == "PERMIT"), 21, 8, false);
                    AddCheckBoxImg(_ws, (RoveIdentity.wIDType == "OTHERS"), 24, 8, false);

                }

                //Gender
                //switch (GuestRoveIdentity.wGender) {
                //    case 'M':
                //        _wsChk.Cells["B8"].Value = true;
                //        break;
                //    case 'F':
                //        _wsChk.Cells["B9"].Value = true;
                //        break;
                //}

                AddCheckBoxImg(_ws, (RoveIdentity.wGender == 'M'), 21, 9, false);
                AddCheckBoxImg(_ws, (RoveIdentity.wGender == 'F'), 24, 9, false);

                _ws.Cells["F10"].Value = RoveIdentity.wIDNo;
                _ws.Cells["B12"].Value = RoveIdentity.wBirthDate == null ? "" : RoveIdentity.wBirthDate.Value.ToString("dd/MM/yyyy");
                _ws.Cells["G12"].Value = RoveIdentity.wBirthPlaceCName;
                _ws.Cells["R12"].Value = RoveIdentity.wNationalityCName;


                switch (RoveIdentity.wProfessionType) {
                    case "10":
                        _ws.Cells["E17"].Value = RoveIdentity.wOccupation;
                        //_wsChk.Cells["B10"].Value = true;
                        break;
                    case "20":
                        _ws.Cells["P17"].Value = RoveIdentity.wOccupation;
                        //_wsChk.Cells["B11"].Value = true;
                        break;
                    case "30":
                        break;
                    case "40":
                        _ws.Cells["E19"].Value = RoveIdentity.wOccupation;
                        //_wsChk.Cells["B12"].Value = true;
                        break;
                    case "50":
                        _ws.Cells["P19"].Value = RoveIdentity.wOccupation;
                        //_wsChk.Cells["B13"].Value = true;
                        break;
                    case "99":
                        _ws.Cells["Y19"].Value = RoveIdentity.wOccupation;
                        //_wsChk.Cells["B14"].Value = true;
                        break;
                }

                AddCheckBoxImg(_ws, (RoveIdentity.wProfessionType == "10"), 1, 15, false);
                AddCheckBoxImg(_ws, (RoveIdentity.wProfessionType == "20"), 11, 15, false);
                AddCheckBoxImg(_ws, (RoveIdentity.wProfessionType == "30"), 24, 15, false);
                AddCheckBoxImg(_ws, (RoveIdentity.wProfessionType == "40"), 1, 17, false);
                AddCheckBoxImg(_ws, (RoveIdentity.wProfessionType == "50"), 11, 17, false);
                AddCheckBoxImg(_ws, (RoveIdentity.wProfessionType == "99"), 24, 17, false);

                _ws.Cells["E22"].Value = RoveIdentity.wCountryCName;
                _ws.Cells["J22"].Value = RoveIdentity.wProvince;
                _ws.Cells["S22"].Value = RoveIdentity.wCity;
                _ws.Cells["AB22"].Value = RoveIdentity.wStreet;

                _ws.Cells["D23"].Value = RoveIdentity.wDoorNo;
                _ws.Cells["K23"].Value = RoveIdentity.wBuilding;
                _ws.Cells["T23"].Value = RoveIdentity.wFloor;
                _ws.Cells["AB23"].Value = RoveIdentity.wFlat;


                AddCheckBoxImg(_ws, true, 1, 25, false);
                AddCheckBoxImg(_ws, false, 1, 26, false);
                AddCheckBoxImg(_ws, false, 1, 27, false);
                AddCheckBoxImg(_ws, false, 13, 25, false);
                AddCheckBoxImg(_ws, false, 13, 26, false);
                AddCheckBoxImg(_ws, false, 13, 27, false);
                AddCheckBoxImg(_ws, false, 23, 26, false);
                AddCheckBoxImg(_ws, false, 23, 27, false);


                //Add Attachment 
                if (RoveIdentity.wDocRowIdID != null && RoveIdentity.wDoc1.Length > 0) AddAttachment(__excel.Worksheets[1], RoveIdentity.wDoc1);
                if (RoveIdentity.wDocRowIdPassport != null && RoveIdentity.wDoc2.Length > 0) AddAttachment(__excel.Worksheets[2], RoveIdentity.wDoc2);


                //3. Transaction Detail

                _ws.Cells["B32"].Value = RoveTranLst.wDate.ToString("dd/MM/yyyy");

                string _wTenderType = TenderTypeLst.Options.Where(x => x.Key.Equals(RoveTranDtlLst.wTenderType)).FirstOrDefault().Title;

                switch (RoveTranDtlLst.wTranType) {
                    case "A":
                        _ws.Cells["N37"].Value = RoveTranDtlLst.wAmountHKD;
                        _ws.Cells["U37"].Value = _wTenderType;
                        //_wsChk.Cells["B24"].Value = true;
                        break;
                    case "B":
                        _ws.Cells["N38"].Value = RoveTranDtlLst.wAmountHKD;
                        _ws.Cells["U38"].Value = _wTenderType;
                        //_wsChk.Cells["B25"].Value = true;
                        break;
                    case "D":
                        _ws.Cells["N39"].Value = RoveTranDtlLst.wAmountHKD;
                        _ws.Cells["U39"].Value = _wTenderType;
                        //_wsChk.Cells["B26"].Value = true;
                        break;
                    case "E":
                        _ws.Cells["N40"].Value = RoveTranDtlLst.wAmountHKD;
                        _ws.Cells["U40"].Value = _wTenderType;
                        //_wsChk.Cells["B27"].Value = true;
                        break;
                    case "H":
                        _ws.Cells["N41"].Value = RoveTranDtlLst.wAmountHKD;
                        _ws.Cells["U41"].Value = _wTenderType;
                        //_wsChk.Cells["B28"].Value = true;
                        break;
                    case "K":
                        _ws.Cells["N45"].Value = RoveTranDtlLst.wAmountHKD;
                        _ws.Cells["U45"].Value = _wTenderType;
                        // _wsChk.Cells["B29"].Value = true;
                        break;
                    case "L":
                        _ws.Cells["N46"].Value = RoveTranDtlLst.wAmountHKD;
                        _ws.Cells["U46"].Value = _wTenderType;
                        //_wsChk.Cells["B30"].Value = true;
                        break;
                    case "N":
                        _ws.Cells["N47"].Value = RoveTranDtlLst.wAmountHKD;
                        _ws.Cells["U47"].Value = _wTenderType;
                        //_wsChk.Cells["B31"].Value = true;
                        break;
                    case "O":
                        _ws.Cells["N48"].Value = RoveTranDtlLst.wAmountHKD;
                        _ws.Cells["U48"].Value = _wTenderType;
                        // _wsChk.Cells["B32"].Value = true;
                        break;
                    case "P":
                        _ws.Cells["N49"].Value = RoveTranDtlLst.wAmountHKD;
                        _ws.Cells["U49"].Value = _wTenderType;
                        //_wsChk.Cells["B33"].Value = true;
                        break;
                    case "Q":
                        _ws.Cells["N50"].Value = RoveTranDtlLst.wAmountHKD;
                        _ws.Cells["U50"].Value = _wTenderType;
                        // _wsChk.Cells["B34"].Value = true;
                        break;
                    case "U":
                        _ws.Cells["N51"].Value = RoveTranDtlLst.wAmountHKD;
                        _ws.Cells["U51"].Value = _wTenderType;
                        //_wsChk.Cells["B35"].Value = true;
                        break;

                }

                AddCheckBoxImg(_ws, (RoveTranDtlLst.wTranType == "A"), 1, 36, false);
                AddCheckBoxImg(_ws, (RoveTranDtlLst.wTranType == "B"), 1, 37, false);
                AddCheckBoxImg(_ws, (RoveTranDtlLst.wTranType == "D"), 1, 38, false);
                AddCheckBoxImg(_ws, (RoveTranDtlLst.wTranType == "E"), 1, 39, false);
                AddCheckBoxImg(_ws, (RoveTranDtlLst.wTranType == "H"), 1, 40, false);
                AddCheckBoxImg(_ws, (RoveTranDtlLst.wTranType == "K"), 1, 44, false);
                AddCheckBoxImg(_ws, (RoveTranDtlLst.wTranType == "L"), 1, 45, false);
                AddCheckBoxImg(_ws, (RoveTranDtlLst.wTranType == "N"), 1, 46, false);
                AddCheckBoxImg(_ws, (RoveTranDtlLst.wTranType == "O"), 1, 47, false);
                AddCheckBoxImg(_ws, (RoveTranDtlLst.wTranType == "P"), 1, 48, false);
                AddCheckBoxImg(_ws, (RoveTranDtlLst.wTranType == "Q"), 1, 49, false);
                AddCheckBoxImg(_ws, (RoveTranDtlLst.wTranType == "U"), 1, 50, false);


                //4. Identification of Beneficiary
                if (RoveTranLst.wHasThirdParty == 'Y') {

                    //_wsChk.Cells["B37"].Value = true;
                    AddCheckBoxImg(_ws, false, 1, 55, true);
                    AddCheckBoxImg(_ws, true, 8, 55, true);

                    RoveIdentity = RoveIdentityLst.Where(x => x.wType.Equals("AGENT")).FirstOrDefault();
                    _ws.Cells["F57"].Value = RoveIdentity.wCName;
                    _ws.Cells["Y57"].Value = RoveIdentity.wMembershipNo;

                    //Type of ID
                    //switch (GuestRoveIdentity.wType) {
                    //    case "MOID":
                    //        _wsChk.Cells["B38"].Value = true;
                    //        break;
                    //    case "HKID":
                    //        _wsChk.Cells["B39"].Value = true;
                    //        break;
                    //    case "CNID":
                    //        _wsChk.Cells["B40"].Value = true;
                    //        break;
                    //    case "PASSPORT":
                    //        _wsChk.Cells["B41"].Value = true;
                    //        break;
                    //    case "PERMIT":
                    //        _wsChk.Cells["B42"].Value = true;
                    //        break;
                    //    case "OTHERS":
                    //        _wsChk.Cells["B43"].Value = true;

                    //        break;
                    //}

                    if (RoveIdentity.wIDType == "ID") {
                        bool isMAC = false;
                        bool isHKG = false;
                        bool isCHN = false;
                        bool isOther = false;
                        switch (RoveIdentity.wIDIssuePlace) {
                            case "MAC":
                                isMAC = true;
                                break;
                            case "HKG":
                                isHKG = true;
                                break;
                            case "CHN":
                                isCHN = true;
                                break;
                            default:
                                isOther = true;
                                _ws.Cells["AB58"].Value = RoveIdentity.wOtherIDType;
                                break;
                        }

                        AddCheckBoxImg(_ws, isMAC, 6, 57, false);
                        AddCheckBoxImg(_ws, isHKG, 10, 57, false);
                        AddCheckBoxImg(_ws, isCHN, 14, 57, false);
                        AddCheckBoxImg(_ws, (RoveIdentity.wIDType == "PASSPORT"), 17, 57, false);
                        AddCheckBoxImg(_ws, (RoveIdentity.wIDType == "PERMIT"), 21, 57, false);
                        AddCheckBoxImg(_ws, isOther, 24, 57, false);

                    } else {

                        AddCheckBoxImg(_ws, (RoveIdentity.wIDType == "MOID"), 6, 57, false);
                        AddCheckBoxImg(_ws, (RoveIdentity.wIDType == "HKID"), 10, 57, false);
                        AddCheckBoxImg(_ws, (RoveIdentity.wIDType == "CNID"), 14, 57, false);
                        AddCheckBoxImg(_ws, (RoveIdentity.wIDType == "PASSPORT"), 17, 57, false);
                        AddCheckBoxImg(_ws, (RoveIdentity.wIDType == "PERMIT"), 21, 57, false);
                        AddCheckBoxImg(_ws, (RoveIdentity.wIDType == "OTHERS"), 24, 57, false);

                    }



                    //Gender
                    //switch (GuestRoveIdentity.wGender) {
                    //    case 'M':
                    //        _wsChk.Cells["B8"].Value = true;
                    //        _wsChk.Cells["B44"].Value = true;
                    //        break;
                    //    case 'F':
                    //        _wsChk.Cells["B9"].Value = true;
                    //        _wsChk.Cells["B45"].Value = true;
                    //        break;
                    //}

                    AddCheckBoxImg(_ws, (RoveIdentity.wGender == 'M'), 21, 58, false);
                    AddCheckBoxImg(_ws, (RoveIdentity.wGender == 'F'), 24, 58, false);

                    _ws.Cells["F59"].Value = RoveIdentity.wIDNo;
                    _ws.Cells["B61"].Value = RoveIdentity.wBirthDate == null ? "" : RoveIdentity.wBirthDate.Value.ToString("dd/MM/yyyy");
                    _ws.Cells["G61"].Value = RoveIdentity.wBirthPlaceCName;
                    _ws.Cells["R61"].Value = RoveIdentity.wNationalityCName;

                    switch (RoveIdentity.wProfessionType) {
                        case "10":
                            _ws.Cells["E66"].Value = RoveIdentity.wOccupation;
                            //_wsChk.Cells["B46"].Value = true;
                            break;
                        case "20":
                            _ws.Cells["P66"].Value = RoveIdentity.wOccupation;
                            //_wsChk.Cells["B47"].Value = true;
                            break;
                        case "40":
                            _ws.Cells["E68"].Value = RoveIdentity.wOccupation;
                            //_wsChk.Cells["B49"].Value = true;
                            break;
                        case "50":
                            _ws.Cells["P68"].Value = RoveIdentity.wOccupation;
                            //_wsChk.Cells["B50"].Value = true;
                            break;
                        case "99":
                            _ws.Cells["Y68"].Value = RoveIdentity.wOccupation;
                            //_wsChk.Cells["B51"].Value = true;
                            break;
                    }

                    AddCheckBoxImg(_ws, (RoveIdentity.wProfessionType == "10"), 1, 64, false);
                    AddCheckBoxImg(_ws, (RoveIdentity.wProfessionType == "20"), 11, 64, false);
                    AddCheckBoxImg(_ws, (RoveIdentity.wProfessionType == "30"), 24, 64, false);
                    AddCheckBoxImg(_ws, (RoveIdentity.wProfessionType == "40"), 1, 66, false);
                    AddCheckBoxImg(_ws, (RoveIdentity.wProfessionType == "50"), 11, 66, false);
                    AddCheckBoxImg(_ws, (RoveIdentity.wProfessionType == "99"), 24, 66, false);


                    //_wsChk.Cells["B52"].Value = true;

                    _ws.Cells["E71"].Value = RoveIdentity.wCountryCName;
                    _ws.Cells["J71"].Value = RoveIdentity.wProvince;
                    _ws.Cells["S71"].Value = RoveIdentity.wCity;
                    _ws.Cells["AB71"].Value = RoveIdentity.wStreet;
                    _ws.Cells["D72"].Value = RoveIdentity.wDoorNo;
                    _ws.Cells["K72"].Value = RoveIdentity.wBuilding;
                    _ws.Cells["T72"].Value = RoveIdentity.wFloor;
                    _ws.Cells["AB72"].Value = RoveIdentity.wFlat;



                } else {
                    //_wsChk.Cells["B36"].Value = true;
                    AddCheckBoxImg(_ws, true, 1, 55, true);
                    AddCheckBoxImg(_ws, false, 8, 55, true);
                }


                AddCheckBoxImg(_ws, (RoveTranLst.wHasThirdParty == 'Y'), 1, 74, false);
                AddCheckBoxImg(_ws, false, 1, 75, false);
                AddCheckBoxImg(_ws, false, 1, 76, false);
                AddCheckBoxImg(_ws, false, 13, 74, false);
                AddCheckBoxImg(_ws, false, 13, 75, false);
                AddCheckBoxImg(_ws, false, 13, 76, false);
                AddCheckBoxImg(_ws, false, 23, 75, false);
                AddCheckBoxImg(_ws, false, 23, 76, false);

                //Add Attachment 
                if (RoveIdentity.wDocRowIdID != null && RoveIdentity.wDoc1.Length > 0) AddAttachment(__excel.Worksheets[3], RoveIdentity.wDoc1);
                if (RoveIdentity.wDocRowIdPassport != null && RoveIdentity.wDoc2.Length > 0) AddAttachment(__excel.Worksheets[4], RoveIdentity.wDoc2);

                switch (RoveTranLst.wSourceOfFund) {
                    case "SAVING":
                        // _wsChk.Cells["B60"].Value = true;
                        break;
                    case "IOU":
                        //_wsChk.Cells["B65"].Value = true;
                        break;
                    case "OTHERS":
                        //_wsChk.Cells["B68"].Value = true;
                        _ws.Cells["T84"].Value = RoveTranLst.wOtherSourceOfFund;
                        break;
                }

                AddCheckBoxImg(_ws, (RoveTranLst.wSourceOfFund == "SAVING"), 1, 79, false);
                AddCheckBoxImg(_ws, false, 1, 80, false);
                AddCheckBoxImg(_ws, (RoveTranLst.wSourceOfFund == "IOU" && RoveTranLst.wHasThirdParty == 'N'), 1, 81, false);
                AddCheckBoxImg(_ws, false, 1, 82, false);
                AddCheckBoxImg(_ws, false, 11, 79, false);
                AddCheckBoxImg(_ws, (RoveTranLst.wSourceOfFund == "IOU" && RoveTranLst.wHasThirdParty == 'Y'), 11, 80, false);
                AddCheckBoxImg(_ws, false, 11, 81, false);
                AddCheckBoxImg(_ws, false, 11, 82, false);
                AddCheckBoxImg(_ws, (RoveTranLst.wSourceOfFund == "OTHERS"), 11, 83, false);

                if (RoveTranLst.wSourceOfFund == "IOU" && RoveTranLst.wHasThirdParty == 'Y')
                    _ws.Cells["AB81"].Value = RoveIdentity.wCName;

                _ws.Cells["B88"].Value = RoveIdentity.wUserCName;
                _ws.Cells["T88"].Value = ((DateTime)RoveIdentity.wDate).ToString("dd/MM/yyyy");
                _ws.Cells["AA88"].Value = RoveIdentity.wUserTel;

                _ws.Cells["B91"].Value = "7.) Wynn Macau Compliance Officer:";
                _ws.Cells["B92"].Value = "     永利澳門合規主任姓名:";

                //set font size
                List<string> Checkmr = new List<string>();

                foreach (var cell in _ws.GetUsedCellRange(true)) {
                    if (cell.MergedRange != null) {
                        if (!Checkmr.Contains(cell.MergedRange.ToString())) {
                            Checkmr.Add(cell.MergedRange.ToString());
                            cell.Style.Font.Size = cell.Style.Font.Size - 30;
                        }
                    } else {
                        cell.Style.Font.Size = cell.Style.Font.Size - 30;
                    }

                }


                var printOptions = _ws.PrintOptions;
                printOptions.HorizontalCentered = true;
                printOptions.LeftMargin = 0;
                printOptions.RightMargin = 0;
                printOptions.TopMargin = 0;
                printOptions.BottomMargin = 0;
                printOptions.PaperType = PaperType.A4;





                return ExportPDF(__excel);

            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }


            return __streamArr;
        }


        private void AddCheckBoxImg(ExcelWorksheet pWS, bool isChecked, int col, int row, bool isGrey) {

            string _CheckBoxIMG = isGrey ? "Image\\RptRove_CheckBox_Grey.png" : "Image\\RptRove_CheckBox.png";
            string _CheckBoxCheckedIMG = isGrey ? "Image\\RptRove_CheckBox_Checked_Grey.png" : "Image\\RptRove_CheckBox_Checked.png";

            pWS.Pictures.Add(Path.Combine(__currDirectory, isChecked ? _CheckBoxCheckedIMG : _CheckBoxIMG), PositioningMode.Move, new AnchorCell(pWS.Columns[col], pWS.Rows[row], 4000, 30000));
        }

        private void AddAttachment(ExcelWorksheet pWS, Binary pAttachment) {
            MemoryStream _Attachment = new MemoryStream(pAttachment.ToArray());
            pWS.Pictures.Add(_Attachment, PositioningMode.MoveAndSize,
                new AnchorCell(pWS.Columns["C"], pWS.Rows[12], 0, 0),// 100, 80,
                ExcelPictureFormat.Jpeg);
        }
    }
}
