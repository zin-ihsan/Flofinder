#include <cstdint>

int predict(float *x)
{
    // x[0]=N, x[1]=P, x[2]=K, x[3]=EC, x[4]=pH, x[5]=Temp, x[6]=Humid
    // Class mapping: 0=Bit, 1=Cabai, 2=Selada, 3=Terong, 4=Tomat

    if (x[3] <= 9.50) {  // EC <= 9.50
        if (x[5] <= 27.20) {  // Temp <= 27.20
            if (x[6] <= 28.81) {  // Humid <= 28.81
                return 4; // tomat
            } else {  // Humid > 28.81
                return 1; // cabe
            }
        } else {  // Temp > 27.20
            return 0; // Bit
        }
    } else {  // EC > 9.50
        if (x[5] <= 26.55) {  // Temp <= 26.55
            if (x[6] <= 45.86) {  // Humid <= 45.86
                if (x[4] <= 8.96) {  // pH <= 8.96
                    return 3; // terong
                } else {  // pH > 8.96
                    return 4; // tomat
                }
            } else {  // Humid > 45.86
                return 3; // terong
            }
        } else {  // Temp > 26.55
            if (x[6] <= 37.84) {  // Humid <= 37.84
                if (x[4] <= 11.04) {  // pH <= 11.04
                    return 2; // selada
                } else {  // pH > 11.04
                    return 4; // tomat
                }
            } else {  // Humid > 37.84
                if (x[2] <= 10.50) {  // K <= 10.50
                    return 0; // Bit
                } else {  // K > 10.50
                    return 2; // selada
                }
            }
        }
    }
}