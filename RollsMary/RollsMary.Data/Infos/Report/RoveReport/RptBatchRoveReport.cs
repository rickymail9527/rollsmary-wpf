using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.IO;
using System.IO.Compression;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 戶口->巨額報表管理
    /// RptBatchRoveReport
    /// </summary>
    public class RptBatchRoveReport : BaseActiveReport, IActiveReport {


        private string P_InputStream;

        public RptBatchRoveReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();

        }

        public byte[] ExportPDFReport() {
            List<RoveRpt> rptLst = new List<RoveRpt>();
            Dictionary<string, byte[]> fileLst = new Dictionary<string, byte[]>();

            P_InputStream = __currDirectory;

            if (__valCollect["pRowID"] is string) rptLst = Newtonsoft.Json.JsonConvert.DeserializeObject<List<RoveRpt>>(__valCollect["pRowID"].ToString());

            foreach (var rpt in rptLst) {
                var nvc = new NameValueCollection();
                nvc.Add("pRowID", rpt.RowID.ToString());
                nvc.Add("pCompNo", rpt.wCompNo.ToString());

                var tmp = new RptRoveReport(nvc).ExportPDFReport();

                fileLst.Add("巨額報表_" + DateTime.Now.ToString("yyyy_MM_dd_HH_mm_ss_fffff") + ".pdf", tmp);
            }

            var zipFile = ArchiveFileInZip(fileLst);

            return zipFile;
        }

        public byte[] ArchiveFileInZip(Dictionary<string, byte[]> binaryFiles) {
            using (var compressedFileStream = new MemoryStream()) {
                //Create an archive and store the stream in memory.
                using (var zipArchive = new ZipArchive(compressedFileStream, ZipArchiveMode.Update, false)) {
                    foreach (var file in binaryFiles) {
                        //Create a zip entry for each attachment
                        var zipEntry = zipArchive.CreateEntry(file.Key);

                        //Get the stream of the attachment
                        using (var originalFileStream = new MemoryStream(file.Value)) {
                            using (var zipEntryStream = zipEntry.Open()) {
                                //Copy the attachment stream to the zip entry stream
                                originalFileStream.CopyTo(zipEntryStream);
                            }
                        }
                    }

                }

                return compressedFileStream.ToArray();
            }
        }

    }

    public class RoveRpt {
        public long RowID { get; set; }
        public int wCompNo { get; set; }
    }
}