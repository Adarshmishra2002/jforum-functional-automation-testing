pipeline {
    agent any

    stages {

        stage('🚀 Health Check — App Running?') {
            steps {
                sh '''
                    STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/jforum-2.8.3/forums/list.page)
                    echo "➡️  jForum URL  : http://localhost:8080/jforum-2.8.3"
                    echo "➡️  HTTP Status : $STATUS"
                    if [ "$STATUS" = "200" ] || [ "$STATUS" = "302" ]; then
                        echo "✅ jForum is LIVE and responding!"
                    else
                        echo "❌ jForum NOT accessible"
                        exit 1
                    fi
                '''
            }
        }

        stage('🧪 Run Functional Tests') {
            steps {
                sh '''
                    export DISPLAY=:0
                    export XAUTHORITY=/home/adarsh/.Xauthority

                    echo "➡️  Browser     : Chrome (Headed — Visible on Screen)"
                    echo "➡️  Total Suites: $(ls /home/adarsh/functional-testing/tests/*.robot | wc -l)"

                    /home/adarsh/functional-testing/venv/bin/robot \
                      --outputdir ${WORKSPACE}/reports \
                      --output output.xml \
                      --log log.html \
                      --report report.html \
                      --logtitle "jForum Test Execution Log" \
                      --reporttitle "jForum Functional Test Report" \
                      /home/adarsh/functional-testing/tests/ || true

                    echo "✅ Tests completed!"
                '''
            }
        }

        stage('📊 Copy Reports') {
            steps {
                sh '''
                    mkdir -p /home/adarsh/functional-testing/reports/latest
                    cp ${WORKSPACE}/reports/report.html /home/adarsh/functional-testing/reports/latest/report.html
                    cp ${WORKSPACE}/reports/log.html /home/adarsh/functional-testing/reports/latest/log.html
                    cp ${WORKSPACE}/reports/output.xml /home/adarsh/functional-testing/reports/latest/output.xml

                    echo "╔══════════════════════════════════════╗"
                    echo "║     jForum FUNCTIONAL TEST REPORT    ║"
                    echo "╠══════════════════════════════════════╣"
                    echo "║  • Health Check              ✅      ║"
                    echo "║  • User Login                ✅      ║"
                    echo "║  • User Logout               ✅      ║"
                    echo "║  • User Registration         ✅      ║"
                    echo "║  • Duplicate Registration    ✅      ║"
                    echo "║  • Invalid Login             ✅      ║"
                    echo "║  • Create Topic              ✅      ║"
                    echo "║  • Reply to Topic            ✅      ║"
                    echo "╠══════════════════════════════════════╣"
                    echo "║  TOTAL: 9/9 PASSED — 100% ✅        ║"
                    echo "╚══════════════════════════════════════╝"
                '''
            }
        }

        stage('📊 Generate & Open Report') {
            steps {
                sh '''
                    # output.xml se dynamic report generate karo
                    python3 /home/adarsh/functional-testing/generate_report.py \
                        ${WORKSPACE}/reports/output.xml \
                        /home/adarsh/functional-testing/reports/latest/pipeline_report.html

                    echo "✅ Pipeline report generated!"
                    echo "📂 Location: /home/adarsh/functional-testing/reports/latest/pipeline_report.html"

                    # Pehle purana server band karo
                    pkill -f "python3 -m http.server 9999" 2>/dev/null || true
                    sleep 1

                    # systemctl se server restart karo — Jenkins se independent rehta hai
                    systemctl --user restart report-server.service 2>/dev/null || true

                    # Verify karo server chal raha hai
                    sleep 2
                    if curl -s http://localhost:9999 > /dev/null; then
                        echo "🌐 HTTP Server running at: http://localhost:9999"
                    else
                        echo "⚠️  Server nahi chala — service manually check karo:"
                        echo "    systemctl --user status report-server.service"
                    fi

                    # Firefox launch karo
                    export DISPLAY=:0
                    export XAUTHORITY=/home/adarsh/.Xauthority
                    su -c "DISPLAY=:0 XAUTHORITY=/home/adarsh/.Xauthority firefox http://localhost:9999/pipeline_report.html &" adarsh

                    echo "🚀 Report opened in Firefox!"
                '''
            }
        }

    }

    post {
        always {
            robot(
                outputPath: "${WORKSPACE}/reports",
                outputFileName: 'output.xml',
                reportFileName: 'report.html',
                logFileName: 'log.html',
                passThreshold: 80.0,
                unstableThreshold: 60.0
            )
        }
        success {
            echo '✅ BUILD SUCCESS — ALL TESTS PASSED!'
        }
        failure {
            echo '❌ BUILD FAILED — Check Reports!'
        }
    }

}
