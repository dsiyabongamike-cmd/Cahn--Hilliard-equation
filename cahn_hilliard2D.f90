program cahn_hilliard2D

 
  implicit none
  ! L = number of lattice points in each direction, Ntime = number of time steps
  integer, parameter :: L = 256, Ntime = 10000
  double precision :: m(0:L+1, 0:L+1), mu(0:L+1, 0:L+1)
  double precision :: a, b, c, dt, dx, pi
  double precision :: x, y, laplacian_m, laplacian_mu
  integer :: i1, j1, i2, j2, n, iostat, frame_num
  character(len=20) :: filename
  integer, parameter :: frame_interval = 100  ! Output every 100 steps
  integer, parameter :: num_frames = Ntime / frame_interval
  
  ! File units for initial and final configurations
  open(unit=14, file='ini_conf_2D.dat', status='replace', iostat=iostat)
  if (iostat /= 0) then
    print *, "Error opening ini_conf_2D.dat"
    stop
  end if
  open(unit=15, file='fin_conf_2D.dat', status='replace', iostat=iostat)
  if (iostat /= 0) then
    print *, "Error opening fin_conf_2D.dat"
    stop
  end if
  
  ! Set value of the variable parameters
  dt = 1.0d-7
  pi = 4.d0 * atan(1.d0)
  dx = 4.d0 * pi / dble(L)
  a = 1.0d0
  b = -1.0d0
  c = 1.0d0
  
  ! Initial configuration as per Group 1 condition
  do i1 = 1, L
    do j1 = 1, L
      x = dble(i1) * dx
      y = dble(j1) * dx
      m(i1, j1) = tanh(((x - pi)**2 + (y - pi)**2 - 2.d0) / sqrt(2.d0))
      write(14, *) x, y, m(i1, j1)
    end do
    write(14, *)
  end do
  flush(14)
  
  ! Save initial configuration as first frame
  frame_num = 0
  write(filename, '(A,I4.4,A)') 'frame_', frame_num, '.dat'
  open(unit=20, file=filename, status='replace', iostat=iostat)
  if (iostat /= 0) then
    print *, "Error opening frame file:", filename
    stop
  end if
  
  do i1 = 1, L
    do j1 = 1, L
      x = dble(i1) * dx
      y = dble(j1) * dx
      write(20, *) x, y, m(i1, j1)
    end do
    write(20, *)
  end do
  close(20)
  
  ! Computation stage (integration over Ntime steps)
  do n = 1, Ntime
    ! Periodic boundary conditions for m
    m(0, 1:L) = m(L, 1:L)
    m(L+1, 1:L) = m(1, 1:L)
    m(1:L, 0) = m(1:L, L)
    m(1:L, L+1) = m(1:L, 1)
    m(0, 0) = m(L, L)
    m(0, L+1) = m(L, 1)
    m(L+1, 0) = m(1, L)
    m(L+1, L+1) = m(1, 1)
    
    ! Compute chemical potential mu = -a * laplacian(m) + b * m + c * m^3
    do i1 = 1, L
      do j1 = 1, L
        laplacian_m = (m(i1+1, j1) + m(i1-1, j1) + m(i1, j1+1) + m(i1, j1-1) - 4.d0 * m(i1, j1)) / dx**2
        mu(i1, j1) = -a * laplacian_m + b * m(i1, j1) + c * m(i1, j1)**3
      end do
    end do
    
    ! Periodic boundary conditions for mu
    mu(0, 1:L) = mu(L, 1:L)
    mu(L+1, 1:L) = mu(1, 1:L)
    mu(1:L, 0) = mu(1:L, L)
    mu(1:L, L+1) = mu(1:L, 1)
    mu(0, 0) = mu(L, L)
    mu(0, L+1) = mu(L, 1)
    mu(L+1, 0) = mu(1, L)
    mu(L+1, L+1) = mu(1, 1)
    
    ! Update m using laplacian of mu
    do i1 = 1, L
      do j1 = 1, L
        laplacian_mu = (mu(i1+1, j1) + mu(i1-1, j1) + mu(i1, j1+1) + mu(i1, j1-1) - 4.d0 * mu(i1, j1)) / dx**2
        m(i1, j1) = m(i1, j1) + dt * laplacian_mu
        if (m(i1, j1) /= m(i1, j1)) then
          print *, "NaN detected at n =", n, "i =", i1, "j =", j1
          stop
        end if
      end do
    end do
    
    ! Save frame at regular intervals
    if (mod(n, frame_interval) == 0) then
      frame_num = n / frame_interval
      write(filename, '(A,I4.4,A)') 'frame_', frame_num, '.dat'
      open(unit=20, file=filename, status='replace', iostat=iostat)
      if (iostat /= 0) then
        print *, "Error opening frame file:", filename
        stop
      end if
      
      do i2 = 1, L
        do j2 = 1, L
          x = dble(i2) * dx
          y = dble(j2) * dx
          write(20, *) x, y, m(i2, j2)
        end do
        write(20, *)
      end do
      close(20)
      
      ! Print progress
      print *, "Frame ", frame_num, " of ", num_frames, " saved."
    end if
    
    ! Write final configuration at the last time step
    if (n == Ntime) then
      do i2 = 1, L
        do j2 = 1, L
          x = dble(i2) * dx
          y = dble(j2) * dx
          write(15, *) x, y, m(i2, j2)
        end do
        write(15, *)
      end do
      flush(15)
    end if
  end do
  
  close(14)
  close(15)
  
  print *, "Simulation complete. ", num_frames+1, " frames generated."
  print *, "Run the gnuplot animation script to create the animation."

end program cahn_hilliard2D
