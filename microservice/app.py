from flask import Flask, request, jsonify
import boto3, uuid, os, json

app = Flask(__name__)
BUCKET = os.environ.get('REPORT_BUCKET') or 'med-reports-example'
s3 = boto3.client('s3')

@app.route('/report', methods=['POST'])
def create_report():
    bundle = request.get_json(force=True)
    report_id = str(uuid.uuid4())
    key = f"reports/{report_id}.json"
    s3.put_object(Bucket=BUCKET, Key=key, Body=json.dumps(bundle), ServerSideEncryption='aws:kms')
    # Optionally publish SNS or EventBridge event here
    return jsonify({'report_id': report_id}), 201

@app.route('/presign/<report_id>')
def presign(report_id):
    key = f"reports/{report_id}.json"
    url = s3.generate_presigned_url('get_object', Params={'Bucket':BUCKET,'Key':key}, ExpiresIn=300)
    return jsonify({'url': url})

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=8080)
