using ExportImage.DataContext;
using Minio;
using Minio.Exceptions;
using NLog;
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.ServiceProcess;
using System.Timers;


namespace ExportImage {
    public partial class ExportImageService : ServiceBase {
        // every hour
        Timer _t = new Timer(3600 * 1000);
        const string MINIO_SERVER = "10.10.0.53:9000";
        const string MINIO_ACCESS_KEY = "4BZ07VE7OK39MCXB9YRV";
        const string MINIO_SECRET_KEY = "wjp5ppfRmpuSyGOAn55gsrelu14mwN8RLvberQoe";
        const string BUCKET_NAME = "rollsmary-live";
        const string FILE_PATH = @"C:\ImageExport";

        private static Logger __logger = LogManager.GetCurrentClassLogger();

        public ExportImageService() {
            InitializeComponent();
        }

        public void StartService() {
            Timer_Elapsed(null, null);
            _t.Start();
        }

        public void StopService() {
            _t.Stop();
            _t.Dispose();
        }

        protected override void OnStart(string[] args) {
            _t.Elapsed += Timer_Elapsed;
            StartService();
        }

        protected override void OnStop() {
            _t.Elapsed -= Timer_Elapsed;
            StopService();
        }

        private void Timer_Elapsed(object sender, ElapsedEventArgs e) {
            _t.Start();
            DateTime _now = DateTime.Now;
            DateTime _endHour = new DateTime(_now.Year, _now.Month, _now.Day, _now.Hour, 0, 0);
            DateTime _startHour = _now.AddHours(-1);

            _startHour = new DateTime(_startHour.Year, _startHour.Month, _startHour.Day, _startHour.Hour, 0, 0);

            string _filePath = "";
            string[] _typeAry = { "ID", "PHOTO" };
            List<long> _rowIDList = new List<long>();
            MemoryStream stream = new MemoryStream();
            FileStream file;
            using (Rollsmary_docDataContext _dc = new Rollsmary_docDataContext()) {
                _rowIDList = _dc.eDocuments.Where(q => q.wRefTable == "mAgent" && _typeAry.Contains(q.wType) && q.wSizeType == 'O' && q.wUpdDt >= _startHour && q.wUpdDt < _endHour).Select(q => q.RowID).ToList();
            }

            eDocument _rowDoc;
            mAgent _docAgent;
            List<mAgent> _authList = new List<mAgent>();
            foreach (long _rowID in _rowIDList) {
                using (Rollsmary_docDataContext _dc = new Rollsmary_docDataContext()) {
                    _rowDoc = _dc.eDocuments.Where(q => q.RowID == _rowID).Take(1).FirstOrDefault();
                }

                using (RollsmaryDataContext _dc = new RollsmaryDataContext()) {
                    _docAgent = _dc.mAgents.Where(q => q.RowID == _rowDoc.wRefRID).Take(1).FirstOrDefault();
                }

                using (RollsmaryDataContext _dc = new RollsmaryDataContext()) {
                    _authList = _dc.mAgents.Where(q => q.wUpLvlAgentCodeIn == _docAgent.wAgentCodeIn && q.wAgentType != "AGENT" && q.wCName == _docAgent.wCName && (q.wStatus == 'A' || q.wStatus == 'I')).ToList();
                }

                foreach (var _auth in _authList) {
                    Directory.CreateDirectory(FILE_PATH);
                    _filePath = FILE_PATH + "\\" + _auth.wAgentCodeIn.ToString() + "_" + _rowDoc.wUpdDt?.ToString("yyyyMMddHHmmssfff") + ".jpg";
                    if (!File.Exists(_filePath)) {
                        stream = new MemoryStream(_rowDoc.wFileData.ToArray());
                        file = new FileStream(_filePath, FileMode.Create, FileAccess.Write);
                        stream.CopyTo(file);
                        file.Close();
                        stream.Close();
                    }
                    file = null;
                    stream = null;

                    UploadMinio(FILE_PATH, _auth.wAgentCodeIn.ToString() + "_" + _rowDoc.wUpdDt?.ToString("yyyyMMddHHmmssfff") + ".jpg");
                }

                _rowDoc = null;

                GC.Collect();
            }
        }

        public async void UploadMinio(string filePath, string filename) {
            MinioClient _minio = new MinioClient(MINIO_SERVER, MINIO_ACCESS_KEY, MINIO_SECRET_KEY);
            LogEventInfo _thisEvent = new LogEventInfo(LogLevel.Trace, "", "");

            string _fileFullPath = filePath + @"\" + filename;
            _thisEvent.Properties["time"] = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss.fff");
            _thisEvent.Properties["type"] = "";
            _thisEvent.Properties["fileFullPath"] = _fileFullPath;
            _thisEvent.Properties["errorMessage"] = "";

            try {
                // Make a bucket on the server, if not already present.
                bool found = await _minio.BucketExistsAsync(BUCKET_NAME);
                if (!found) {
                    await _minio.MakeBucketAsync(BUCKET_NAME, "us-east-1");
                }
                // Upload a file to bucket.
                await _minio.PutObjectAsync(BUCKET_NAME, filename, _fileFullPath, "image/jpeg");
                _thisEvent.Properties["type"] = "SUCCESS";
                __logger.Trace(_thisEvent);
                File.Delete(_fileFullPath);
            } catch (MinioException e) {
                _thisEvent.Properties["type"] = "EXCEPTION";
                _thisEvent.Properties["errorMessage"] = e.message;
                __logger.Trace(_thisEvent);
            }
        }
    }

    public class LogModel {
        public string time { get { return DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss.fff"); } }

        public string fileFullPath { get; set; }

        public string errorMessage { get; set; }

    }
}
