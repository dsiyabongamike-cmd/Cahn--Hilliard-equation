program swifthohenberg
! L = number of lattice points, Ntime = number of time steps
integer, parameter :: L = 256, Ntime = 1000
double precision :: m(L,L), b, epsilon
! Declare m_temp as an array for new values
double precision :: m_temp(L,L)
! Arrays to store Laplacian values
double precision :: laplacian(L,L), biharmonic(L,L)
! Array for m^3 values
double precision :: m_cubed(L,L)
double precision :: dt, dx, rnd
integer :: i, j, n, sample, plus1(L), minus1(L)
!==========================================================
! Open files for writing
open(unit=6, file='ini_conf.dat')
open(unit=7, file='fin_conf.dat')
! Set value of the variable parameters
dt = 0.005d0  ! Smaller time step for stability
dx = 1.d0
sample = Ntime/10
! Control parameters
b = -1.d0
epsilon = 0.5d0  ! Standard control parameter for Swift-Hohenberg
! Seed of the random number generator
call random_seed()
!---------------------------------------------------------------
! Initial random configuration represented by fluctuation of
! field between [-0.1,0.1], and record the profile in a file
do j = 1, L
    do i = 1, L
        call random_number(rnd) ! rnd is random in [0, 1]
        m(i,j) = 0.1d0*(rnd-0.5d0)
        write(6,*) i, j, m(i,j)
    end do
    write(6,*)
end do
!===============================================================
! Applying periodic boundary conditions
DO i = 1, L
    plus1(i) = i+1
    minus1(i) = i-1
ENDDO
plus1(L) = 1
minus1(1) = L
!=============================================================
!Computation stage (integration)
print *, "Starting simulation..."
do n = 1, Ntime
    ! First calculate the Laplacian for all points
    do j = 1, L
        do i = 1, L
            laplacian(i,j) = (m(plus1(i),j) + m(minus1(i),j) + m(i,plus1(j)) + m(i,minus1(j)) &
                          - 4.d0*m(i,j))/dx**2
        end do
    end do
    
    ! Now calculate the biharmonic (Laplacian of Laplacian)
    do j = 1, L
        do i = 1, L
            biharmonic(i,j) = (laplacian(plus1(i),j) + laplacian(minus1(i),j) + &
                             laplacian(i,plus1(j)) + laplacian(i,minus1(j)) - &
                             4.d0*laplacian(i,j))/dx**2
        end do
    end do
    
    ! Calculate m^3 for all points
    do j = 1, L
        do i = 1, L
            m_cubed(i,j) = m(i,j)**3
        end do
    end do
    
    ! Swift-Hohenberg equation update
    ! dm/dt = εm - (1+∇²)²m - m³
    ! = εm - m - 2∇²m - ∇⁴m - m³
    do j = 1, L
        do i = 1, L
            m_temp(i,j) = m(i,j) + dt*( epsilon*m(i,j) - m(i,j) - &
                        2.0d0*laplacian(i,j) - biharmonic(i,j) - m_cubed(i,j) )
        end do
    end do
    
    ! Copy the new values back to the original array
    m = m_temp
    
    ! Output at sample intervals
    if (mod(n, sample) == 0) then
        do j = 1, L
            do i = 1, L
                write(7,*) i, j, m(i,j)
            end do
            write(7,*)
        end do
        write(7,*)
        print *, "Progress: ", n, "/", Ntime, " steps completed"
    end if
end do

! Close files
close(6)
close(7)
print *, "Simulation completed successfully!"
END program
