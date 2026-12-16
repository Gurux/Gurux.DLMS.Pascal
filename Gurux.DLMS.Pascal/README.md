See An [Gurux](https://www.gurux.fi/ "Gurux") for an overview.

Join the Gurux Community or follow [@Gurux](https://twitter.com/guruxorg "@Gurux") for project updates.

Gurux.DLMS library is a high-performance Delphi component that helps you to read you DLMS/COSEM compatible electricity, gas or water meters. We have try to make component so easy to use that you do not need understand protocol at all.

For more info check out [Gurux.DLMS](https://www.gurux.fi/Gurux.DLMS "Gurux.DLMS").

We are updating documentation on Gurux web page. 

Read should read [DLMS/COSEM FAQ](https://www.gurux.fi/DLMSCOSEMFAQ) and [basics](https://www.gurux.fi/DLMSInNutshell) first to get started. 

Read Instructions for making your own [meter reading application](https://www.gurux.org/DLMSIntro) or build own 
DLMS/COSEM [meter/simulator/proxy](https://www.gurux.fi/Gurux.DLMS.Server).

Ideas and discussions
=========================== 

If you have problems or ideas you can ask your questions in Gurux [Forum](https://www.gurux.fi/forum). Please, create a new topic when you have a new question.
This is the best place for bringing opinions and contributions. 

Contribute
=========================== 

If you want to add the code, you need to sign the [Contributor Agreement](https://www.gurux.fi/files/ContributorAgreement.dotx)

Reporting issues and feature requests
=========================== 

DLMS is a complex protocol, and an idea that seems good in theory may not work with all meters. Before reposting the issue it's good to talk from the problem in [Gurux forum](https://www.gurux.fi/forum).
Inability to read the meter is not an issue.
You can report the [issues](https://www.gurux.fi/project/issues/gurux.dlms.delphi). 

Dual license
=========================== 
Gurux products are [dual licensed](https://gurux.fi/OpenSource).

Development
=========================== 

You do not necessary need to use Gurux media component like gurux.net.delphi or gurux.serial.delphi 
You can use any connection library you want to.
Gurux.DLMS classes only generate and parse the DLMS data.

You can get [source codes](https://www.github.com/gurux/gurux.dlms.delphi) 

Reading the meter
=========================== 

Read this first.
https://www.gurux.fi/Gurux.DLMS.Client

COSEM objects are described here:
https://www.gurux.fi/Gurux.DLMS.Objects

Certificate provisioning on Windows
====================================

The client example can generate P-256 keys and request certificates from the [Gurux certificate service](https://certificates.gurux.fi/). Use a test meter with Security Setup version 1, Security Suite 1 and permission to generate keys, request certificates, import and export them.

```text
Gurux.DLMS.Client.Example.Delphi.exe -h 127.0.0.1 -p 4059 -i WRAPPER -c 48 -s 1 -a High -P Gurux -N 0.0.43.0.0.255
```

**The `-N` option replaces the meter's signing and key agreement keys.** Run it from a private working directory. Existing files for the same system titles are overwritten.

The client uses Windows CNG and CryptoAPI to generate two local keys and verify all four PKCS#10 requests. It submits the requests over HTTPS using WinHTTP. The client stores unencrypted PKCS#8 private keys in `Keys` and signed certificates in `Certificates`. The meter's private keys stay on the meter. After importing the certificates the client exports each by entity and by issuer and serial number and compares the bytes.
