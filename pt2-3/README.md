# Pt2.3 — Cloud Architecting (S3 Cafe + EFS)

Aquesta carpeta conté només els lliuraments de la pràctica Pt2.3. No s'han modificat les carpetes `pt1-4-ex1`, `pt1-4-ex2` ni `pt2-2`.

## Activitat 1 — Module 4: Adding a Storage Layer with Amazon S3

**Challenge (Cafe) lab: Creating a Static Website for the Cafe**

S'ha creat un lloc web estàtic a Amazon S3 per al Cafè: s'ha pujat el codi HTML/CSS i les imatges, s'ha configurat el bucket per a allotjament web, s'ha aplicat una política pública de lectura i s'ha configurat el document d'índex i la pàgina d'error. També s'ha respost el qüestionari del lab.

- Compte AWS del lab: `654654140539`
- Bucket origen: `cafe-aran-s3-pt23-654654140539`
- Bucket de recuperació (DR): `cafe-aran-s3-dr-pt23-654654140539`
- Endpoint del lloc web: `http://cafe-aran-s3-pt23-654654140539.s3-website-us-east-1.amazonaws.com/`
- Rol: `CafeRole`
- Respostes del qüestionari: `1=No`, `2=B`, `3=No`, `4=No`

Fitxers: `web/`, `s3-bucket-policy.json`, `s3-website-config.json` i el material oficial desat a `s3-lab/`.

**Resultat: 29/29** — captura a `assets/s3-score.png`.

## Activitat 2 — Module 5: Adding a Compute Layer Using Amazon EC2

**Guided lab: Introducing Amazon Elastic File System (Amazon EFS)**

S'ha creat un grup de seguretat que permet NFS (TCP 2049) des de la instància client, s'ha creat el sistema de fitxers EFS amb mount targets a dues subnets, s'ha muntat via NFSv4.1 a la instància EC2 i s'ha executat el benchmark `fio` sobre el fitxer `fio-efs-test.img` de 10 GiB.

- Compte AWS del lab: `381492165079` (regió `us-east-1`)
- VPC: `vpc-03382ad1801eb6742`
- SG client (EFSClient): `sg-019499b9e73cff1e2`
- SG dels mount targets: `sg-08c5e10b079b9726e`
- File system: `fs-0bf70efb5e2933a13` (nom `My First EFS File System`, `generalPurpose`, `bursting`)
- Mount targets: `fsmt-0cb5ec352f034c1b0`, `fsmt-0cbf5efd454dfaa49`
- Instància EC2: `i-0ab74244acaec2689` (IP pública `52.6.229.66`)
- Muntatge: `/home/ec2-user/efs`

Comanda de muntatge i prova de rendiment:

```bash
sudo mkdir efs
sudo mount -t nfs4 -o nfsvers=4.1,rsize=1048576,wsize=1048576,hard,timeo=600,retrans=2,noresvport \
  fs-0bf70efb5e2933a13.efs.us-east-1.amazonaws.com:/ efs

sudo fio --name=fio-efs --filesize=10G --filename=./efs/fio-efs-test.img \
  --bs=1M --nrfiles=1 --direct=1 --sync=0 --rw=write --iodepth=200 --ioengine=libaio
```

Notes: el *grader* de Vocareum fa connexió SSH a la instància amb la clau del workspace. La clau RSA del lab era rebutjada pel client SSH antic del *grader* (només SHA-1); s'ha generat una clau ECDSA P-256, s'ha autoritzat a `ec2-user` i s'ha desat com a `work/.ssh/labsuser.pem` al workspace. Amb això el *grader* ja ha pogut verificar el fitxer de 10 GiB.

**Resultat: 15/15** — captura a `assets/efs-score.png`.

## Lliurament

`asix2opt_cloud_ra1ra2_pt2.3.pdf` és el document oficial amb les dues captures de puntuació inserides, per pujar a Moodle.
