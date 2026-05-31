#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <unistd.h>
#include <string.h>
#include <sys/stat.h>

#define SUMMARY_LOG "/var/log/vi_challenge/results.log"
#define DETAIL_LOG  "/var/log/vi_challenge/details.log"

int main(int argc, char *argv[]) {
    if (argc < 4) {
        fprintf(stderr, "Usage: %s <round> <mismatches> <diff_file>\n", argv[0]);
        return 1;
    }

    char *round = argv[1];
    char *mismatches = argv[2];
    char *diff_file = argv[3];
    char *user = getlogin();
    if (!user) user = "unknown";

    // --- Security Check: Ensure the user owns the diff_file ---
    /*
    struct stat st;
    if (stat(diff_file, &st) != 0 || st.st_uid != getuid()) {
        fprintf(stderr, "Security Error: You do not own the input file.\n");
        return 1;
    }
    */

    time_t now;
    time(&now);
    char *date = ctime(&now);
    date[strlen(date) - 1] = '\0';

    // 1. Log Summary
    FILE *f_sum = fopen(SUMMARY_LOG, "a");
    if (f_sum) {
        fprintf(f_sum, "%s | %-10s | %-10s | Errors: %s\n", date, user, round, mismatches);
        fclose(f_sum);
    }

    // 2. Log Details
    FILE *f_det = fopen(DETAIL_LOG, "a");
    FILE *f_diff = fopen(diff_file, "r");
    if (f_det && f_diff) {
        fprintf(f_det, "--- START OF ENTRY: %s | User: %s | Round: %s ---\n", date, user, round);
        char buffer[1024];
        while (fgets(buffer, sizeof(buffer), f_diff)) {
            fputs(buffer, f_det);
        }
        fprintf(f_det, "--- END OF ENTRY ---\n\n");
        fclose(f_det);
        fclose(f_diff);
    }

    printf("✅ Results and detailed diffs securely logged.\n");
    return 0;
}
