//Local
// export const apisc_root = "http://localhost/RollsMary.WebAPI.SC";
// export const apitg_root = "http://localhost/RollsMary.WebAPI.TG";

// NIck
// export const apisc_root = "http://192.168.0.244/RollsMary.WebAPI.SC";
// export const apitg_root = "http://192.168.0.244/RollsMary.WebAPI.TG";

// export const apisc_root = "http://192.168.0.146/RollsMary.WebAPI.SC";
// export const apitg_root = "http://192.168.0.146/RollsMary.WebAPI.TG";

// UAT
// export const apisc_root = "http://10.201.80.11:8902";
// export const apitg_root = "http://10.201.80.11:8908";

export const apisc_root = "http://rlx-gw-test.scgdomain.com:8902";
// export const apitg_root = "http://10.201.80.11:8908";

//Live
// export const apisc_root = "http://rlx-gw01.scgdomain.com:8902";
// export const apitg_root = "http://localhost/RollsMary.WebAPI.TG";

export function getLicenseKey(sys_source) {
  let wLicenseKey;
  switch (sys_source) {
    case "TG":
      wLicenseKey = "9cca66dc-7539-40b0-b2e2-e980c5402a5e";
      break;

    case "SUN":
      wLicenseKey = "cc944270-fa49-404b-b602-1473f6e117dd";
      break;

    case "SUNTRIP":
      wLicenseKey = "cc944270-fa49-404b-b602-1473f6e117dd";
      break;

    case "BTM":
      wLicenseKey = "42e1b32782cf58bc453499d5177c6c7d";
      break;

    default:
      wLicenseKey = "";
  }
  return wLicenseKey;
}

export function getPublicKey(sys_source) {
  let wPublicKey;
  switch (sys_source) {
    case "SUN":
      wPublicKey =
        "-----BEGIN PUBLIC KEY-----" +
        "MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQChoE6Jb8I5r26H+NOLostSPL7T" +
        "brBvAJK+ESe5/1OXC6iYRw08mu7EPjINLB+7cTfKRLQ/zut6GG4OtqQOnc+fHq0X" +
        "gV9VEBaYhWLAkS3x2Dd7vuZsi8FJcnzQmKssvAJwryCFr7arYd//wYrxf5qAFNHn" +
        "GUBQ/kNZAnCMH9ykqQIDAQAB" +
        "-----END PUBLIC KEY-----";
      break;

    case "TG":
    case "SUNTRIP":
      wPublicKey =
        "-----BEGIN PUBLIC KEY-----" +
        "MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQCroL6e0rWJdFZua4CfyYlb9fCi" +
        "Z1NvUM5GA0VAEps3iCiz0NcKaogwAOdoUjD4QggwMp/iwJ446BQ2vHvPtcnLzvDw" +
        "Wgp3yq0n/ok+V16oIIT1UK+h1t2kR1ZuuPIXmjuYSi+pvkgSJTC2VnHAkNXfMEY4" +
        "ifGmcQdgp5OIxmGmRwIDAQAB" +
        "-----END PUBLIC KEY-----";
      break;

    case "BTM":
      wPublicKey =
        "-----BEGIN PUBLIC KEY-----" +
        "MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQDTCgO10eQS1ANAki5Av6TILOTJ" +
        "cHfZxzDjE77+dP5/DzSxUnOBRbP5SGVtjkUPHsnxrvZ6UOvVf3ZavjeAfkuztomB" +
        "9RZF0ZLX3f9/pumtvzQQ8bgDMi5Td+QFJ2egru8KEkKi4vlrAP0gn2fODMldx6mF" +
        "L9wCaTnAEnmfcYITfQIDAQAB" +
        "-----END PUBLIC KEY-----";
      break;

    default:
      wPublicKey = "";
  }
  return wPublicKey;
}

export function getPrivateKey(sys_source) {
  let PrivateKey;
  switch (sys_source) {
    case "SCSERVICE":
      PrivateKey =
        "-----BEGIN RSA PRIVATE KEY-----" +
        "MIIEwAIBADANBgkqhkiG9w0BAQEFAASCBKowggSmAgEAAoIBAQDGKCIKS0zkIkFm" +
        "d+hWo2uWwaVx3Q1g17vNT9PKjsdEXhZNh4tjHF3L78q/hO/2g7HI6vYlE+97HroE" +
        "dBoT2N9XFlMNd1Dn+nJlmZ1XEkrp9VHAmPxrRbpUenfGhEcc9w11vt1n1f7Lc1vV" +
        "jzoyH2dd0WLsaMnqQjr+RKG5vYDCItYOMyHezvxmOYbSoB/gUdbqgOV72Nq1zOSa" +
        "tFcQ+baA84JOFPhaieLtKozE1hmn1S8u8SzacM+Y95q6u9c1pabpzChldITp0JGt" +
        "Rl0P/EcuYeDu/B74TsjytOAfMW0vBDTYezjJ/QA3wGWRZUgGDO5z/zH2A72dctdy" +
        "1zTxZ5jVAgMBAAECggEBAKl4D0zAg50kUsyAxjq6frwrFwSfad6mAl6f4+D7ZR5q" +
        "XSanQqVb0Dgm9z3+Qn+Qt86+bA7f0tN4PtyqMtdAhhnj5NnCbnZHMekEjJS390vJ" +
        "28Yc0NwpgSbYqnEkFfGGtIM73fz8/nEfUq39VWcihnOtLK5FHFJ1nCBzr+C7WlAs" +
        "mQiWD4b40R0OVLuNH48QGX94AwXaGCS+/oIkubB6F4dJ054GuKDPbPO1FILiWb5N" +
        "M8mKllXEuuUQZolrQxcp9bCkIwUJQhUmagRZ5FTfjStlbV87vaOgr22G48xr6hN/" +
        "YPX9RAV+vC+Z4QBhqp7CDG6vSTEZFqnZL0uvCQek6e0CgYEA/RFXSS3koi/SaYck" +
        "r3t+qdPSxeVDBPrcCHFZxSGx/Vk9ckw1+VgvyrLSiJsbNPkhh7DCojVqnVWQespn" +
        "MF+IcbBZ3inBKiy8WYCtbP7q88Lol/vl4O3MFS/slfIogcFESceATS+e14WWR/66" +
        "wfyFhDpXi5K4xZ8A8bzNnKf5a2sCgYEAyHPpvEk7sFdWJbs/dq2DOH2qD4n0r8/o" +
        "yJuUYqgBotBnMUp1sOUAWao2ulJNnVc6ABRUcVSODTQ/KobkdaSoX6hc3Z5u+r0K" +
        "SNUsMEuDWNdzH+Kkw9xOD/HC9Bi/ZA6prWP/LCyDVt3Y3gZpMhJ6Y0QCspz1wCvK" +
        "g5NqMoaiXL8CgYEAl+67SrIE2+J+HuEGA1zPNMJ5flogHHNHesIitRl/tKzJGT/r" +
        "/6EUQEuP3nfQo8MWgFJ858nOElt2fGHcBcy1LBxGN/01fU6SXeHFPPTmtiZEYkrX" +
        "Pm1F40p8baGO9CfGCc1+l9iJMrd+/AZQtXoX5sToHmGeEPdfJ8LEZtLqCbUCgYEA" +
        "wT/uoRVBNDqe1PV2s6WIElgkMaLggPbCB1Tmc05hdWPReJW+bPH5qngNFwftx7im" +
        "NBllZ3ULFfO+yfMOIdTCdqZMEWSCvbyuQ5UwascCNA5R8PWBv0mPAJQlTUrmiUIR" +
        "lxYGlcG8RWzPfQ1VMW7bCwQwTZ5A1inhrYPbKCbgNOUCgYEAvTvLdg1shTyd69rv" +
        "/CZiFQFiSraD6b0DWBja2SyMNOuxuDTsOPbSzL9qiB0mDHR+9l6H+QuBXWEajOQq" +
        "RZHL/MAvRGTSHeG8elIeav1Ia3Oa8F4wPrjc3apXdeYyf1bdMiMk0zzj6cMPDuO7" +
        "kfiILB5Afm/7e90RQeEx4AVwx8A=" +
        "-----END RSA PRIVATE KEY-----";
      break;

    default:
      PrivateKey = "";
  }
  return PrivateKey;
}
